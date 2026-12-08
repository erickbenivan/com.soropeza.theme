/******************************************************************************
 * Soropeza Theme for iDempiere                                               *
 * Copyright (C) Sergio Oropeza                                               *
 * This program is free software; you can redistribute it and/or modify it    *
 * under the terms version 2 of the GNU General Public License as published   *
 * by the Free Software Foundation, or (at your option) any later version.    *
 *****************************************************************************/
package com.soropeza.theme.form;

import java.math.BigDecimal;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Properties;
import java.util.regex.Pattern;

import org.compiere.Adempiere;
import org.compiere.model.MDashboardContent;
import org.compiere.model.MMessage;
import org.compiere.model.MSysConfig;
import org.compiere.model.MUserDefTheme;
import org.compiere.model.MUserDefThemeDetail;
import org.compiere.model.Query;
import org.compiere.util.CacheMgt;
import org.compiere.util.DB;
import org.compiere.util.Env;
import org.compiere.util.Language;
import org.compiere.util.Util;

/**
 * Reads and writes every setting of the Soropeza theme.
 *
 * Nothing here is new dictionary: the settings live in standard tables (AD_SysConfig,
 * AD_Message, AD_UserDef_Theme, PA_DashboardContent) so they keep working, and can still be
 * edited, without this form.
 */
public class ThemeStore {

	/* SysConfig, System tenant */
	public static final String ACCENT_COLOR = "SOP_THEME_ACCENT_COLOR";
	/** Font size in px of the field labels of data windows; the stylesheet only accepts LABEL_FONT_SIZES */
	public static final String LABEL_FONT_SIZE = "SOP_THEME_LABEL_FONT_SIZE";
	public static final String[] LABEL_FONT_SIZES = { "11", "12", "13", "14", "15", "16" };
	public static final String HERO_COLOR = "SOP_LOGIN_HERO_COLOR";
	public static final String HERO_LOGO_WHITE = "SOP_LOGIN_HERO_LOGO_WHITE";
	public static final String LOGO_LARGE = MSysConfig.ZK_LOGO_LARGE;
	public static final String LOGIN_LEFT_PANEL = MSysConfig.APPLICATION_LOGIN_LEFT_PANEL_SHOWN;
	/* SysConfig, tenant level */
	public static final String LABEL_ABOVE_INPUT = MSysConfig.ZK_FIELD_LABEL_ABOVE_INPUT;

	public static final String DEFAULT_ACCENT = "#2563eb";
	public static final String DEFAULT_HERO_COLOR = "#1E40AF";

	/** Theme the plugin styles */
	public static final String THEME = "iceblue_c";
	public static final String DARK_STYLESHEET = "/css/modern-dark.css.dsp";
	public static final String LOGIN_ZUL = "zul/login/login.zul";
	public static final String MODERN_LOGIN_ZUL = "zul/login/modern-login.zul";

	private static final Pattern HEX_COLOR = Pattern.compile("#[0-9a-fA-F]{3}([0-9a-fA-F]{3})?");

	/** Login brand panel texts: key, Spanish default, English default */
	public static final String[][] HERO_TEXTS = {
		{ "SOP_LoginHeroName", "iDempiere", "iDempiere" },
		{ "SOP_LoginHeroSubtitle", Adempiere.SUB_TITLE, Adempiere.SUB_TITLE },
		{ "SOP_LoginHeroBadge", "Código abierto · GPL v2", "Open source · GPL v2" },
		{ "SOP_LoginHeroTitle", "Toda tu empresa, en un solo sistema", "Your whole business, in one system" },
		{ "SOP_LoginHeroText", "ERP, CRM y SCM de código abierto, desarrollado y mantenido por una comunidad global.",
			"Open source ERP, CRM and SCM, built and maintained by a global community." },
		{ "SOP_LoginHeroCard1Title", "Finanzas", "Finance" },
		{ "SOP_LoginHeroCard1Text", "Contabilidad, impuestos y tesorería.", "Accounting, taxes and treasury." },
		{ "SOP_LoginHeroCard2Title", "Ventas y compras", "Sales and purchasing" },
		{ "SOP_LoginHeroCard2Text", "Pedidos, facturación y pagos.", "Orders, invoicing and payments." },
		{ "SOP_LoginHeroCard3Title", "Inventario", "Inventory" },
		{ "SOP_LoginHeroCard3Text", "Almacenes, lotes y producción.", "Warehouses, lots and manufacturing." },
	};
	/** Text that hides an element of the login brand panel */
	public static final String HIDDEN = "-";

	/** Dashboard gadgets: zul, Spanish name, English name, column, line */
	public static final Object[][] GADGETS = {
		{ "/zul/sop/kpi.zul", "Indicadores", "Indicators", 0, 0 },
		{ "/zul/sop/pending.zul", "Pendientes", "Pending documents", 0, 1 },
		{ "/zul/sop/performance.zul", "Desempeño", "Performance", 1, 1 },
	};

	private final Properties ctx;
	private final int clientId;

	public ThemeStore(Properties ctx) {
		this.ctx = ctx;
		this.clientId = Env.getAD_Client_ID(ctx);
	}

	public int getClientId() {
		return clientId;
	}

	/** Settings of the System tenant can only be changed while logged in to it */
	public boolean isSystem() {
		return clientId == 0;
	}

	public static boolean isHexColor(String value) {
		return value != null && HEX_COLOR.matcher(value.trim()).matches();
	}

	/** Entity type for new records: the plugin's own when its 2Pack is installed */
	private String entityType() {
		if (clientId != 0)
			return "U";
		int n = DB.getSQLValueEx(null, "SELECT COUNT(*) FROM AD_EntityType WHERE EntityType='SOP'");
		return n > 0 ? "SOP" : "U";
	}

	/* ------------------------------------------------------------------ */
	/* SysConfig                                                          */
	/* ------------------------------------------------------------------ */

	/**
	 * @return the value stored for this tenant (organization *), or null.
	 * Read straight from the table: the MSysConfig cache can be older than the last save.
	 */
	public String getSysConfig(String name) {
		return getSysConfig(name, clientId);
	}

	public String getSysConfig(String name, int adClientId) {
		String value = DB.getSQLValueStringEx(null,
			"SELECT Value FROM AD_SysConfig WHERE Name=? AND AD_Client_ID=? AND AD_Org_ID=0 AND IsActive='Y'",
			name, adClientId);
		return value == null ? null : value.trim();
	}

	/** @return the tenant value, else the System one, else the default */
	public String getEffectiveSysConfig(String name, String defaultValue) {
		String value = getSysConfig(name);
		if (Util.isEmpty(value) && clientId != 0)
			value = getSysConfig(name, 0);
		return Util.isEmpty(value) ? defaultValue : value;
	}

	/**
	 * Store a value for the current tenant. An empty value removes the record (or deactivates
	 * it when it belongs to the core dictionary), so the code default applies again.
	 */
	public void setSysConfig(String name, String value, String description, String configurationLevel, String trxName) {
		MSysConfig cfg = new Query(ctx, MSysConfig.Table_Name, "Name=? AND AD_Client_ID=? AND AD_Org_ID=0", trxName)
			.setParameters(name, clientId)
			.first();
		value = value == null ? "" : value.trim();
		// an inactive record counts as missing: never touch a record whose value is not changing
		String current = cfg != null && cfg.isActive() && cfg.getValue() != null ? cfg.getValue().trim() : "";
		if (value.equals(current))
			return;
		if (value.length() == 0) {
			if ("D".equals(cfg.getEntityType())) {
				cfg.setIsActive(false);
				cfg.saveEx();
			} else {
				cfg.deleteEx(true);
			}
			return;
		}
		if (cfg == null) {
			cfg = new MSysConfig(ctx, 0, trxName);
			cfg.setAD_Org_ID(0);
			cfg.setName(name);
			cfg.setDescription(description);
			cfg.setConfigurationLevel(configurationLevel);
			cfg.setEntityType(entityType());
		}
		cfg.setValue(value);
		cfg.setIsActive(true);
		cfg.saveEx();
	}

	/* ------------------------------------------------------------------ */
	/* Login brand panel texts (AD_Message SOP_LoginHero*)                 */
	/* ------------------------------------------------------------------ */

	/** @return base language first, then every other system language: AD_Language -> name */
	public Map<String, String> getLanguages() {
		Map<String, String> languages = new LinkedHashMap<String, String>();
		String base = Language.getBaseAD_Language();
		languages.put(base, Language.getLanguage(base).getName());
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = DB.prepareStatement("SELECT AD_Language, Name FROM AD_Language"
				+ " WHERE IsSystemLanguage='Y' AND IsActive='Y' AND AD_Language<>? ORDER BY Name", null);
			pstmt.setString(1, base);
			rs = pstmt.executeQuery();
			while (rs.next())
				languages.put(rs.getString(1), rs.getString(2));
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			DB.close(rs, pstmt);
		}
		return languages;
	}

	public static String defaultText(String[] heroText, String adLanguage) {
		return adLanguage != null && adLanguage.startsWith("es") ? heroText[1] : heroText[2];
	}

	/**
	 * @return key -> (AD_Language -> text) for the messages that exist and are active.
	 * A language without translation gets the base text, as the login panel does.
	 */
	public Map<String, Map<String, String>> getHeroTexts(Map<String, String> languages) {
		Map<String, Map<String, String>> texts = new HashMap<String, Map<String, String>>();
		String base = Language.getBaseAD_Language();
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = DB.prepareStatement("SELECT m.Value, m.MsgText, t.AD_Language, t.MsgText FROM AD_Message m"
				+ " LEFT JOIN AD_Message_Trl t ON (t.AD_Message_ID=m.AD_Message_ID AND t.IsActive='Y')"
				+ " WHERE m.Value LIKE 'SOP_LoginHero%' AND m.IsActive='Y'", null);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				Map<String, String> byLanguage = texts.get(rs.getString(1));
				if (byLanguage == null) {
					byLanguage = new HashMap<String, String>();
					for (String language : languages.keySet())
						byLanguage.put(language, rs.getString(2));
					texts.put(rs.getString(1), byLanguage);
				}
				String language = rs.getString(3);
				if (language != null && !language.equals(base) && languages.containsKey(language))
					byLanguage.put(language, rs.getString(4));
			}
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			DB.close(rs, pstmt);
		}
		return texts;
	}

	/**
	 * Store the texts of one message. Missing messages are only created when the texts differ
	 * from the defaults, so an untouched form leaves the dictionary as it is.
	 */
	public void setHeroText(String[] heroText, Map<String, String> byLanguage, String trxName) {
		String key = heroText[0];
		String base = Language.getBaseAD_Language();
		MMessage msg = new Query(ctx, MMessage.Table_Name, "Value=?", trxName).setParameters(key).first();
		if (msg == null || !msg.isActive()) {
			boolean allDefault = true;
			for (Map.Entry<String, String> e : byLanguage.entrySet())
				if (!e.getValue().equals(defaultText(heroText, e.getKey())))
					allDefault = false;
			if (allDefault) // an inactive message is the same as a missing one
				return;
		}
		boolean created = false;
		if (msg == null) {
			msg = new MMessage(ctx, 0, trxName);
			msg.setValue(key);
			msg.setMsgType(MMessage.MSGTYPE_Information);
			msg.setEntityType(entityType());
			created = true;
		}
		String baseText = byLanguage.get(base);
		if (created || !baseText.equals(msg.getMsgText()) || !msg.isActive()) {
			msg.setMsgText(baseText);
			msg.setIsActive(true);
			msg.saveEx();
		}
		Timestamp now = new Timestamp(System.currentTimeMillis());
		int userId = Env.getAD_User_ID(ctx);
		for (Map.Entry<String, String> e : byLanguage.entrySet()) {
			if (e.getKey().equals(base))
				continue;
			// only the rows whose text changed: an untouched copy of the base text stays IsTranslated=N
			int n = DB.executeUpdateEx("UPDATE AD_Message_Trl SET MsgText=?, IsTranslated='Y', IsActive='Y', Updated=?, UpdatedBy=?"
				+ " WHERE AD_Message_ID=? AND AD_Language=? AND (MsgText<>? OR IsActive='N')",
				new Object[] { e.getValue(), now, userId, msg.getAD_Message_ID(), e.getKey(), e.getValue() }, trxName);
			if (n == 0 && DB.getSQLValueEx(trxName, "SELECT COUNT(*) FROM AD_Message_Trl WHERE AD_Message_ID=? AND AD_Language=?",
					msg.getAD_Message_ID(), e.getKey()) == 0) {
				DB.executeUpdateEx("INSERT INTO AD_Message_Trl (AD_Message_ID, AD_Language, AD_Client_ID, AD_Org_ID, IsActive,"
					+ " Created, CreatedBy, Updated, UpdatedBy, MsgText, IsTranslated, AD_Message_Trl_UU)"
					+ " VALUES (?,?,0,0,'Y',?,?,?,?,?,'Y',?)",
					new Object[] { msg.getAD_Message_ID(), e.getKey(), now, userId, now, userId, e.getValue(),
						java.util.UUID.randomUUID().toString() }, trxName);
			}
		}
	}

	/* ------------------------------------------------------------------ */
	/* Theme Customization (AD_UserDef_Theme)                              */
	/* ------------------------------------------------------------------ */

	/** One AD_UserDef_Theme record of the current tenant, or a new one */
	public static class ThemeScope {
		public int id;
		public int orgId;
		/** 0 = any */
		public int roleId;
		/** 0 = any */
		public int userId;
		public String stylesheet;
		public int details;
		public boolean dark;
		public boolean removed;
		/** touched in the form: only those are saved */
		public boolean changed;

		public boolean isOtherStylesheet() {
			return !Util.isEmpty(stylesheet, true) && !DARK_STYLESHEET.equals(stylesheet);
		}

		public boolean sameScope(ThemeScope other) {
			return orgId == other.orgId && roleId == other.roleId && userId == other.userId;
		}
	}

	public List<ThemeScope> getThemeScopes() {
		List<ThemeScope> list = new ArrayList<ThemeScope>();
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = DB.prepareStatement("SELECT t.AD_UserDef_Theme_ID, t.AD_Org_ID, COALESCE(t.AD_Role_ID,0), COALESCE(t.AD_User_ID,0),"
				+ " t.Stylesheet, (SELECT COUNT(*) FROM AD_UserDef_Theme_Detail d WHERE d.AD_UserDef_Theme_ID=t.AD_UserDef_Theme_ID AND d.IsActive='Y')"
				+ " FROM AD_UserDef_Theme t WHERE t.AD_Client_ID=? AND t.Theme=? AND t.IsActive='Y'"
				+ " ORDER BY COALESCE(t.AD_User_ID,0), COALESCE(t.AD_Role_ID,0), t.AD_Org_ID", null);
			pstmt.setInt(1, clientId);
			pstmt.setString(2, THEME);
			rs = pstmt.executeQuery();
			while (rs.next()) {
				ThemeScope s = new ThemeScope();
				s.id = rs.getInt(1);
				s.orgId = rs.getInt(2);
				s.roleId = rs.getInt(3);
				s.userId = rs.getInt(4);
				s.stylesheet = rs.getString(5);
				s.details = rs.getInt(6);
				s.dark = DARK_STYLESHEET.equals(s.stylesheet);
				list.add(s);
			}
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {
			DB.close(rs, pstmt);
		}
		return list;
	}

	/** Apply the dark mode choice of one scope */
	public void saveThemeScope(ThemeScope scope, String name, String trxName) {
		// read the record again: setModernLogin may have deleted it or changed its details in this same save
		MUserDefTheme theme = scope.id > 0
			? new Query(ctx, MUserDefTheme.Table_Name, "AD_UserDef_Theme_ID=?", trxName).setParameters(scope.id).first()
			: null;
		boolean wantDark = scope.dark && !scope.removed;
		if (theme == null && wantDark) {
			// an inactive record with the same scope is not listed, but the unique index still sees it: reuse it
			theme = new Query(ctx, MUserDefTheme.Table_Name, "AD_Client_ID=? AND Theme=? AND AD_Org_ID=?"
				+ " AND COALESCE(AD_Role_ID,0)=? AND COALESCE(AD_User_ID,0)=?", trxName)
				.setParameters(clientId, THEME, scope.orgId, scope.roleId, scope.userId)
				.first();
			if (theme != null && !theme.isActive()) {
				theme.setIsActive(true);
				theme.setStylesheet(DARK_STYLESHEET);
				theme.saveEx();
				return;
			}
		}
		if (theme == null) {
			if (!wantDark)
				return;
			theme = new MUserDefTheme(ctx, 0, trxName);
			theme.setAD_Org_ID(scope.orgId);
			if (scope.roleId > 0)
				theme.setAD_Role_ID(scope.roleId);
			if (scope.userId > 0)
				theme.setAD_User_ID(scope.userId);
			theme.setTheme(THEME);
			theme.setName(name);
		}
		if (wantDark) {
			if (!DARK_STYLESHEET.equals(theme.getStylesheet())) {
				theme.setStylesheet(DARK_STYLESHEET);
				theme.saveEx();
			}
			return;
		}
		// a record with another stylesheet was not made by this form: never delete or clear it
		if (scope.isOtherStylesheet())
			return;
		int details = DB.getSQLValueEx(trxName,
			"SELECT COUNT(*) FROM AD_UserDef_Theme_Detail WHERE AD_UserDef_Theme_ID=?", theme.getAD_UserDef_Theme_ID());
		// An empty record would still win the best match and hide broader records: remove it
		if (details == 0) {
			theme.deleteEx(true);
		} else if (!Util.isEmpty(theme.getStylesheet(), true)) {
			theme.setStylesheet(null);
			theme.saveEx();
		}
	}

	/** System tenant record for every user and role, where the login page looks */
	private MUserDefTheme getLoginTheme(String trxName) {
		return new Query(ctx, MUserDefTheme.Table_Name,
			"AD_Client_ID=0 AND Theme=? AND AD_Org_ID=0 AND AD_Role_ID IS NULL AND AD_User_ID IS NULL", trxName)
			.setParameters(THEME)
			.first();
	}

	private MUserDefThemeDetail getLoginDetail(MUserDefTheme theme, String trxName) {
		return new Query(ctx, MUserDefThemeDetail.Table_Name, "AD_UserDef_Theme_ID=? AND CurrentValue=?", trxName)
			.setParameters(theme.getAD_UserDef_Theme_ID(), LOGIN_ZUL)
			.first();
	}

	public boolean isModernLogin() {
		MUserDefTheme theme = getLoginTheme(null);
		if (theme == null || !theme.isActive())
			return false;
		MUserDefThemeDetail detail = getLoginDetail(theme, null);
		return detail != null && detail.isActive() && MODERN_LOGIN_ZUL.equals(detail.getNewValue());
	}

	public void setModernLogin(boolean on, String name, String trxName) {
		MUserDefTheme theme = getLoginTheme(trxName);
		if (theme == null) {
			if (!on)
				return;
			theme = new MUserDefTheme(ctx, 0, trxName);
			theme.setAD_Org_ID(0);
			theme.setTheme(THEME);
			theme.setName(name);
			theme.saveEx();
		} else if (on && !theme.isActive()) {
			// the old stylesheet (e.g. dark mode) was off while inactive: keep it off
			theme.setIsActive(true);
			theme.setStylesheet(null);
			theme.saveEx();
		}
		MUserDefThemeDetail detail = getLoginDetail(theme, trxName);
		if (on) {
			if (detail == null) {
				detail = new MUserDefThemeDetail(ctx, 0, trxName);
				detail.setAD_Org_ID(0);
				detail.setAD_UserDef_Theme_ID(theme.getAD_UserDef_Theme_ID());
				detail.setCurrentValue(LOGIN_ZUL);
			}
			detail.setNewValue(MODERN_LOGIN_ZUL);
			detail.setIsActive(true);
			detail.saveEx();
			return;
		}
		if (detail != null && MODERN_LOGIN_ZUL.equals(detail.getNewValue()))
			detail.deleteEx(true);
		int others = DB.getSQLValueEx(trxName,
			"SELECT COUNT(*) FROM AD_UserDef_Theme_Detail WHERE AD_UserDef_Theme_ID=?", theme.getAD_UserDef_Theme_ID());
		if (others == 0 && Util.isEmpty(theme.getStylesheet(), true))
			theme.deleteEx(true);
	}

	/* ------------------------------------------------------------------ */
	/* Dashboard gadgets (PA_DashboardContent)                             */
	/* ------------------------------------------------------------------ */

	/** Dashboard Content for every user and role: NULL or 0 in both columns */
	private static final String FOR_EVERYONE = "COALESCE(AD_User_ID,0)=0 AND COALESCE(AD_Role_ID,0)=0";

	/**
	 * @return 1 active in this tenant, 2 active in the System tenant (shared), 0 otherwise.
	 * Only records for every user and role count. Like the core (MDashboardContent.getForSessionQuery),
	 * an empty user or role is NULL or 0; 0 is the column default, so records made in the window have it.
	 */
	public int getGadgetState(String zul) {
		int id = DB.getSQLValueEx(null, "SELECT MAX(AD_Client_ID)+1 FROM PA_DashboardContent"
			+ " WHERE ZulFilePath=? AND AD_Client_ID IN (0,?) AND IsActive='Y' AND " + FOR_EVERYONE,
			zul, clientId);
		if (id <= 0)
			return 0;
		return id - 1 == clientId ? 1 : 2;
	}

	/**
	 * Turn one of the plugin gadgets on or off for the tenant. A new Dashboard Content gets its name in
	 * the base language plus a translation for every system language (Spanish or English), so the title
	 * follows the language of each session.
	 */
	public void setGadget(Object[] gadget, boolean on, String trxName) {
		String zul = (String) gadget[0];
		MDashboardContent content = new Query(ctx, MDashboardContent.Table_Name,
			"ZulFilePath=? AND AD_Client_ID=? AND " + FOR_EVERYONE, trxName)
			.setParameters(zul, clientId)
			.setOrderBy("IsActive DESC, PA_DashboardContent_ID")
			.first();
		if (content == null) {
			if (!on)
				return;
			content = new MDashboardContent(ctx, 0, trxName);
			content.setAD_Org_ID(0);
			content.setName(gadgetName(gadget, Language.getBaseAD_Language()));
			content.setZulFilePath(zul);
			content.setColumnNo((Integer) gadget[3]);
			content.setLine(BigDecimal.valueOf((Integer) gadget[4]));
			content.setIsShowInDashboard(true);
			content.setIsCollapsible(true);
		} else if (content.isActive() == on) {
			return;
		}
		boolean created = content.get_ID() <= 0;
		content.setIsActive(on);
		content.saveEx();
		if (created)
			translateGadget(content, gadget, trxName);
	}

	private static String gadgetName(Object[] gadget, String adLanguage) {
		return (String) (adLanguage != null && adLanguage.startsWith("es") ? gadget[1] : gadget[2]);
	}

	/** Name of a new gadget in each system language (insert or update of the _Trl rows) */
	private void translateGadget(MDashboardContent content, Object[] gadget, String trxName) {
		List<String> languages = new ArrayList<String>(getLanguages().keySet());
		languages.remove(Language.getBaseAD_Language());
		Timestamp now = new Timestamp(System.currentTimeMillis());
		int userId = Env.getAD_User_ID(ctx);
		for (String language : languages) {
			String name = gadgetName(gadget, language);
			int n = DB.executeUpdateEx("UPDATE PA_DashboardContent_Trl SET Name=?, IsTranslated='Y', Updated=?, UpdatedBy=?"
				+ " WHERE PA_DashboardContent_ID=? AND AD_Language=?",
				new Object[] { name, now, userId, content.getPA_DashboardContent_ID(), language }, trxName);
			if (n == 0) {
				DB.executeUpdateEx("INSERT INTO PA_DashboardContent_Trl (PA_DashboardContent_ID, AD_Language, AD_Client_ID,"
					+ " AD_Org_ID, IsActive, Created, CreatedBy, Updated, UpdatedBy, Name, IsTranslated, PA_DashboardContent_Trl_UU)"
					+ " VALUES (?,?,?,0,'Y',?,?,?,?,?,'Y',?)",
					new Object[] { content.getPA_DashboardContent_ID(), language, content.getAD_Client_ID(), now, userId,
						now, userId, name, java.util.UUID.randomUUID().toString() }, trxName);
			}
		}
	}

	/* ------------------------------------------------------------------ */

	/** Drop the caches that hold what was just saved */
	public static void resetCaches() {
		CacheMgt.get().reset(MSysConfig.Table_Name);
		CacheMgt.get().reset(MMessage.Table_Name);
		CacheMgt.get().reset(MUserDefTheme.Table_Name);
		CacheMgt.get().reset(MDashboardContent.Table_Name);
	}
}
