package com.soropeza.theme.dashboard;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.RejectedExecutionException;
import java.util.logging.Level;

import org.adempiere.util.ServerContext;
import org.compiere.Adempiere;
import org.compiere.model.MGoal;
import org.compiere.model.MSysConfig;
import org.compiere.util.CLogger;
import org.compiere.util.DB;
import org.compiere.util.Env;

/**
 * Loads the performance goals of a user for the "Performance" dashboard gadget without blocking the page.
 * <p>
 * Core {@link MGoal#getUserGoals(Properties, int)} recalculates every stale goal synchronously, running the
 * measure SQL while the dashboard renders. On a large database a single measure (e.g. GardenWorld's
 * "Open Invoices", invoiceOpen() per invoice) takes minutes and the whole Home tab stays on "Processing".
 * Here the goals are returned with their last stored values and stale ones are recalculated in the
 * background, at most one recalculation per goal at a time; the next dashboard load shows the new values.
 */
public final class GoalLoader {

	private static final CLogger log = CLogger.getCLogger(GoalLoader.class);

	/** PA_Goal_IDs being recalculated right now (JVM wide) */
	private static final Set<Integer> running = ConcurrentHashMap.newKeySet();

	private GoalLoader() {
	}

	/**
	 * @param ctx        session context
	 * @param AD_User_ID user
	 * @return active goals of the user (same selection as core), with their stored values
	 */
	public static MGoal[] getUserGoals(Properties ctx, int AD_User_ID) {
		List<MGoal> list = new ArrayList<MGoal>();
		String sql = "SELECT * FROM PA_Goal g WHERE IsActive='Y' AND AD_Client_ID=?"
			+ " AND ((AD_User_ID IS NULL AND AD_Role_ID IS NULL) OR AD_User_ID=?"
			+ " OR EXISTS (SELECT * FROM AD_User_Roles ur WHERE ur.AD_User_ID=? AND g.AD_Role_ID=ur.AD_Role_ID AND ur.IsActive='Y'))"
			+ " ORDER BY SeqNo";
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = DB.prepareStatement(sql, null);
			pstmt.setInt(1, Env.getAD_Client_ID(ctx));
			pstmt.setInt(2, AD_User_ID);
			pstmt.setInt(3, AD_User_ID);
			rs = pstmt.executeQuery();
			while (rs.next())
				list.add(new MGoal(ctx, rs, null));
		} catch (Exception e) {
			log.log(Level.SEVERE, sql, e);
		} finally {
			DB.close(rs, pstmt);
		}

		List<Integer> stale = new ArrayList<Integer>();
		long interval = MSysConfig.getIntValue(MSysConfig.ZK_DASHBOARD_PERFORMANCE_REFRESH_INTERVAL, 1800000,
			Env.getAD_Client_ID(ctx));
		for (MGoal goal : list) {
			if (goal.getDateLastRun() == null || System.currentTimeMillis() - goal.getDateLastRun().getTime() > interval)
				stale.add(goal.getPA_Goal_ID());
		}
		if (!stale.isEmpty() && !Env.isReadOnlySession())
			refresh(ctx, stale);
		return list.toArray(new MGoal[list.size()]);
	}

	/** Recalculate the given goals in a background thread with a copy of the session context */
	private static void refresh(Properties ctx, List<Integer> goalIds) {
		final List<Integer> todo = new ArrayList<Integer>();
		for (Integer id : goalIds) {
			if (running.add(id))
				todo.add(id);
		}
		if (todo.isEmpty())
			return;
		final Properties threadCtx = new Properties();
		threadCtx.putAll(ctx);
		try {
			Adempiere.getThreadPoolExecutor().submit(() -> {
				try {
					ServerContext.setCurrentInstance(threadCtx);
					for (Integer id : todo) {
						try {
							MGoal goal = new MGoal(threadCtx, id, null);
							// recheck: another session may have refreshed it meanwhile
							goal.updateGoal(false);
						} catch (Exception e) {
							log.log(Level.WARNING, "PA_Goal_ID=" + id, e);
						} finally {
							running.remove(id);
						}
					}
				} finally {
					for (Integer id : todo)
						running.remove(id);
					ServerContext.dispose();
				}
			});
		} catch (RejectedExecutionException e) {
			// pool shutting down: let the next render try again
			running.removeAll(todo);
			log.log(Level.WARNING, "Goal refresh not scheduled", e);
		}
	}
}
