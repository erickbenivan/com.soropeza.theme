/******************************************************************************
 * Soropeza Theme for iDempiere                                               *
 * Copyright (C) Sergio Oropeza                                               *
 * This program is free software; you can redistribute it and/or modify it    *
 * under the terms version 2 of the GNU General Public License as published   *
 * by the Free Software Foundation, or (at your option) any later version.    *
 *****************************************************************************/
package com.soropeza.theme.form;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;

import org.adempiere.webui.component.Button;
import org.adempiere.webui.component.Checkbox;
import org.adempiere.webui.component.Label;
import org.adempiere.webui.component.Listbox;
import org.adempiere.webui.component.ListItem;
import org.adempiere.webui.component.Tab;
import org.adempiere.webui.component.Tabbox;
import org.adempiere.webui.component.Tabpanel;
import org.adempiere.webui.component.Tabpanels;
import org.adempiere.webui.component.Tabs;
import org.adempiere.webui.component.Textbox;
import org.adempiere.webui.editor.WSearchEditor;
import org.adempiere.webui.panel.ADForm;
import org.adempiere.webui.theme.ThemeManager;
import org.adempiere.webui.window.Dialog;
import org.compiere.model.MColumn;
import org.compiere.model.MLookup;
import org.compiere.model.MLookupFactory;
import org.compiere.model.MOrg;
import org.compiere.model.MRole;
import org.compiere.model.MUser;
import org.compiere.util.CLogger;
import org.compiere.util.DB;
import org.compiere.util.DisplayType;
import org.compiere.util.Env;
import org.compiere.util.Language;
import org.compiere.util.Trx;
import org.compiere.util.Util;
import org.zkoss.zk.ui.Component;
import org.zkoss.zk.ui.event.Events;
import org.zkoss.zk.ui.util.Clients;
import org.zkoss.zul.Div;
import org.zkoss.zul.Hlayout;
import org.zkoss.zul.Image;
import org.zkoss.zul.Span;
import org.zkoss.zul.Toolbarbutton;
import org.zkoss.zul.Vlayout;

import com.soropeza.theme.form.ThemeStore.ThemeScope;

/**
 * Theme Configuration: every setting of the Soropeza theme on one screen.
 *
 * Register it in AD_Form with Classname = com.soropeza.theme.form.ThemeConfigForm (the 2Pack does).
 * The fragment shares the class loader of org.adempiere.ui.zk, so the core DefaultFormFactory finds
 * the class without any OSGi service.
 *
 * Settings of the System tenant (accent color, login) are read-only from other tenants; the tenant
 * settings (labels above fields, dark mode, dashboard gadgets) apply to the tenant logged in.
 */
public class ThemeConfigForm extends ADForm {

	private static final long serialVersionUID = 1L;
	private static final CLogger log = CLogger.getCLogger(ThemeConfigForm.class);

	private static final String[] PRESETS = {
		"#2563eb", "#0f766e", "#16a34a", "#7c3aed", "#db2777", "#dc2626", "#ea580c", "#475569"
	};

	/**
	 * Sample styles: Spanish name, English name, Spanish hint, English hint, accent color, login hero color.
	 * Every accent keeps white button text at WCAG AA (4.5:1 or more).
	 */
	private static final String[][] STYLES = {
		{ "Océano", "Ocean", "El azul de siempre: sobrio y neutro.", "The classic blue: sober and neutral.", "#2563eb", "#1e40af" },
		{ "Esmeralda", "Emerald", "Fresco: salud, servicios, agro.", "Fresh: health, services, agriculture.", "#047857", "#064e3b" },
		{ "Bosque", "Forest", "Natural: alimentos, campo, sostenibilidad.", "Natural: food, farming, sustainability.", "#15803d", "#14532d" },
		{ "Petróleo", "Teal", "Técnico: logística, industria, energía.", "Technical: logistics, industry, energy.", "#0e7490", "#164e63" },
		{ "Violeta", "Violet", "Moderno: tecnología, educación, diseño.", "Modern: technology, education, design.", "#6d28d9", "#4c1d95" },
		{ "Frambuesa", "Raspberry", "Cálido: moda, retail, cosmética.", "Warm: fashion, retail, cosmetics.", "#be185d", "#831843" },
		{ "Terracota", "Terracotta", "Enérgico: construcción, restaurantes.", "Energetic: construction, restaurants.", "#c2410c", "#7c2d12" },
		{ "Grafito", "Graphite", "Corporativo: finanzas, legal, consultoría.", "Corporate: finance, legal, consulting.", "#334155", "#0f172a" },
	};

	private boolean es;
	private ThemeStore store;
	private final List<Div> styleCards = new ArrayList<Div>();

	/* Appearance */
	private ColorField accentField;
	private Label accentContrast;
	private Checkbox labelAboveInput;
	private Listbox labelSize;
	private Label labelSample;

	/* Dark mode */
	private List<ThemeScope> scopes;
	private Vlayout scopeList;
	private Listbox scopeType;
	private Listbox scopeRole;
	private Listbox scopeOrg;
	private WSearchEditor scopeUser;
	private Div scopeRoleBox;
	private Div scopeUserBox;

	/* Login */
	private Checkbox modernLogin;
	private Listbox leftPanel;
	private ColorField heroColor;
	private Textbox logoUrl;
	private Listbox logoWhite;
	private Div preview;
	private Image previewLogo;
	private Label previewName;
	private Label previewTitle;

	/* Login texts */
	private Map<String, String> languages;
	private final Map<String, Map<String, Textbox>> textFields = new HashMap<String, Map<String, Textbox>>();
	private final Map<String, Checkbox> textVisible = new HashMap<String, Checkbox>();

	/* Dashboard */
	private final List<Checkbox> gadgetChecks = new ArrayList<Checkbox>();

	private Label status;

	@Override
	protected void initForm() {
		es = Env.getAD_Language(Env.getCtx()).startsWith("es");
		store = new ThemeStore(Env.getCtx());
		setSclass("sop-cfg");
		setHeight("100%");
		setWidth("100%");
		build();
	}

	private String t(String spanish, String english) {
		return es ? spanish : english;
	}

	/* ================================================================== */
	/* Layout                                                             */
	/* ================================================================== */

	private void build() {
		getChildren().clear();
		textFields.clear();
		textVisible.clear();
		gadgetChecks.clear();
		styleCards.clear();

		Div root = new Div();
		root.setSclass("sop-cfg-root");
		appendChild(root);

		Div header = new Div();
		header.setSclass("sop-cfg-header");
		Label title = new Label(t("Configuración del tema", "Theme Configuration"));
		title.setSclass("sop-cfg-title");
		header.appendChild(title);
		String client = DB.getSQLValueStringEx(null, "SELECT Name FROM AD_Client WHERE AD_Client_ID=?", store.getClientId());
		Label subtitle = new Label(t("Empresa: ", "Tenant: ") + client
			+ (store.isSystem() ? "" : t("  ·  Lo que es de System se muestra en solo lectura",
				"  ·  System settings are shown read-only")));
		subtitle.setSclass("sop-cfg-subtitle");
		header.appendChild(subtitle);
		if (!ThemeStore.THEME.equals(ThemeManager.getTheme()))
			header.appendChild(banner(t("El tema activo es \"" + ThemeManager.getTheme() + "\". Este plugin estiliza \"iceblue_c\": "
				+ "cambiar el SysConfig ZK_THEME para verlo.",
				"The active theme is \"" + ThemeManager.getTheme() + "\". This plugin styles \"iceblue_c\": "
				+ "set SysConfig ZK_THEME to see it."), true));
		root.appendChild(header);

		Tabbox tabbox = new Tabbox();
		tabbox.setSclass("sop-cfg-tabbox");
		tabbox.setVflex("1");
		Tabs tabs = new Tabs();
		Tabpanels panels = new Tabpanels();
		tabbox.appendChild(tabs);
		tabbox.appendChild(panels);
		addTab(tabs, panels, t("Apariencia", "Appearance"), buildAppearance());
		addTab(tabs, panels, t("Modo oscuro", "Dark mode"), buildDarkMode());
		addTab(tabs, panels, t("Login", "Login"), buildLogin());
		addTab(tabs, panels, t("Textos del login", "Login texts"), buildTexts());
		addTab(tabs, panels, t("Dashboard", "Dashboard"), buildDashboard());
		root.appendChild(tabbox);

		Div footer = new Div();
		footer.setSclass("sop-cfg-footer");
		status = new Label();
		status.setSclass("sop-cfg-status");
		footer.appendChild(status);
		Button reload = new Button();
		reload.setLabel(t("Recargar", "Reload"));
		reload.setSclass("sop-cfg-secondary");
		reload.setTooltiptext(t("Descartar los cambios sin guardar", "Discard unsaved changes"));
		reload.addEventListener(Events.ON_CLICK, e -> build());
		footer.appendChild(reload);
		Button save = new Button();
		save.setLabel(t("Guardar", "Save"));
		save.setSclass("sop-cfg-save");
		save.addEventListener(Events.ON_CLICK, e -> save());
		footer.appendChild(save);
		root.appendChild(footer);

		refreshPreview();
		refreshStyleCards();
	}

	private void addTab(Tabs tabs, Tabpanels panels, String label, Component content) {
		Tab tab = new Tab(label);
		tabs.appendChild(tab);
		Tabpanel panel = new Tabpanel();
		panel.setSclass("sop-cfg-panel");
		panel.appendChild(content);
		panels.appendChild(panel);
	}

	private Div section(String title, String intro) {
		Div section = new Div();
		section.setSclass("sop-cfg-section");
		Label h = new Label(title);
		h.setSclass("sop-cfg-section-title");
		section.appendChild(h);
		if (intro != null) {
			Label p = new Label(intro);
			p.setSclass("sop-cfg-section-intro");
			p.setMultiline(true);
			section.appendChild(p);
		}
		return section;
	}

	/** One setting: label and help on the left, control on the right */
	private Div setting(Component parent, String label, String help, Component control) {
		Div row = new Div();
		row.setSclass("sop-cfg-row");
		Div text = new Div();
		text.setSclass("sop-cfg-row-text");
		Label l = new Label(label);
		l.setSclass("sop-cfg-label");
		text.appendChild(l);
		if (help != null) {
			Label h = new Label(help);
			h.setSclass("sop-cfg-help");
			h.setMultiline(true);
			text.appendChild(h);
		}
		row.appendChild(text);
		Div ctl = new Div();
		ctl.setSclass("sop-cfg-row-control");
		ctl.appendChild(control);
		row.appendChild(ctl);
		parent.appendChild(row);
		return row;
	}

	private Div banner(String text, boolean warning) {
		Div div = new Div();
		div.setSclass(warning ? "sop-cfg-banner sop-cfg-banner-warning" : "sop-cfg-banner");
		Label l = new Label(text);
		l.setMultiline(true);
		div.appendChild(l);
		return div;
	}

	private Div systemOnlyBanner() {
		return banner(t("Estos valores son del client System y valen para todas las empresas. Para cambiarlos, "
			+ "abrir esta forma con un rol del client System.",
			"These values belong to the System tenant and apply to every tenant. To change them, open this "
			+ "form with a System tenant role."), false);
	}

	private Listbox select(String[][] options, String value) {
		Listbox list = new Listbox();
		list.setMold("select");
		for (String[] option : options) {
			ListItem item = list.appendItem(option[1], option[0]);
			if (option[0].equals(value))
				list.setSelectedItem(item);
		}
		if (list.getSelectedIndex() < 0 && list.getItemCount() > 0)
			list.setSelectedIndex(0);
		return list;
	}

	private static String selected(Listbox list) {
		ListItem item = list.getSelectedItem();
		return item == null || item.getValue() == null ? "" : item.getValue().toString();
	}

	/* ------------------------------------------------------------------ */
	/* Appearance                                                          */
	/* ------------------------------------------------------------------ */

	private Component buildAppearance() {
		Vlayout content = new Vlayout();
		content.setSclass("sop-cfg-content");

		Div styles = section(t("Estilos de ejemplo", "Sample styles"),
			t("Combinaciones listas de color de acento y color del login. Un clic llena los dos campos (este y el de "
				+ "la pestaña Login); nada cambia hasta pulsar Guardar.",
				"Ready-made pairs of accent color and login color. One click fills both fields (this one and the one "
				+ "in the Login tab); nothing changes until you press Save."));
		Div gallery = new Div();
		gallery.setSclass("sop-cfg-styles");
		for (String[] style : STYLES)
			gallery.appendChild(styleCard(style));
		styles.appendChild(gallery);
		content.appendChild(styles);

		Div colors = section(t("Color de acento", "Accent color"),
			t("El color de botones, enlaces, pestañas activas, foco y selección, en claro y en oscuro. "
				+ "Los tonos de hover, fondo suave y selección se calculan a partir de él.",
				"The color of buttons, links, active tabs, focus and selection, in light and dark mode. "
				+ "Hover, soft background and selection shades are derived from it."));
		if (!store.isSystem())
			colors.appendChild(systemOnlyBanner());
		accentField = new ColorField(store.getSysConfig(ThemeStore.ACCENT_COLOR, 0), ThemeStore.DEFAULT_ACCENT);
		accentField.setDisabled(!store.isSystem());
		accentContrast = new Label();
		accentContrast.setSclass("sop-cfg-contrast");
		Vlayout accentBox = new Vlayout();
		accentBox.appendChild(accentField);
		accentBox.appendChild(accentContrast);
		accentField.setOnChange(() -> {
			refreshContrast();
			refreshStyleCards();
		});
		setting(colors, "SOP_THEME_ACCENT_COLOR",
			t("Vacío = azul por defecto (" + ThemeStore.DEFAULT_ACCENT + "). Se ve al recargar el navegador (Ctrl+Shift+R).",
				"Empty = default blue (" + ThemeStore.DEFAULT_ACCENT + "). Shows after a browser reload (Ctrl+Shift+R)."),
			accentBox);
		refreshContrast();
		content.appendChild(colors);

		Div windows = section(t("Ventanas de datos", "Data windows"), null);
		labelAboveInput = new Checkbox();
		labelAboveInput.setLabel(t("Etiquetas arriba de cada campo", "Labels above each field"));
		labelAboveInput.setChecked("Y".equalsIgnoreCase(store.getEffectiveSysConfig(ThemeStore.LABEL_ABOVE_INPUT, "N")));
		setting(windows, "ZK_FIELD_LABEL_ABOVE_INPUT",
			t("Opción nativa de iDempiere para la que está pensado el tema: campos de 32px, grupos como tarjetas y "
				+ "más aire entre filas. Aplica a esta empresa" + (store.isSystem() ? " (en System: valor por defecto de todas)" : "")
				+ ", al abrir una ventana nueva.",
				"Native iDempiere option the theme is designed for: 32px fields, field groups as cards and more "
				+ "room between rows. Applies to this tenant" + (store.isSystem() ? " (from System: default for all)" : "")
				+ ", on the next window opened."),
			labelAboveInput);

		String[][] sizes = new String[ThemeStore.LABEL_FONT_SIZES.length + 1][];
		sizes[0] = new String[] { "", t("Por defecto (12px arriba del campo, 13px al lado)",
			"Default (12px above the field, 13px beside it)") };
		for (int i = 0; i < ThemeStore.LABEL_FONT_SIZES.length; i++)
			sizes[i + 1] = new String[] { ThemeStore.LABEL_FONT_SIZES[i], ThemeStore.LABEL_FONT_SIZES[i] + " px" };
		String currentSize = store.getSysConfig(ThemeStore.LABEL_FONT_SIZE, 0);
		labelSize = select(sizes, currentSize == null ? "" : currentSize.trim());
		labelSize.setDisabled(!store.isSystem());
		labelSize.addEventListener(Events.ON_SELECT, e -> refreshLabelSample());
		Vlayout sizeBox = new Vlayout();
		sizeBox.appendChild(labelSize);
		Div sample = new Div();
		sample.setSclass("sop-cfg-label-sample");
		labelSample = new Label(t("Socio del negocio", "Business partner"));
		labelSample.setSclass("sop-cfg-label-sample-text");
		sample.appendChild(labelSample);
		Div sampleInput = new Div();
		sampleInput.setSclass("sop-cfg-label-sample-input");
		sampleInput.appendChild(new Label("Patio Fun Inc."));
		sample.appendChild(sampleInput);
		sizeBox.appendChild(sample);
		setting(windows, "SOP_THEME_LABEL_FONT_SIZE",
			t("Tamaño del texto de las etiquetas de todos los campos, en las ventanas de datos. Es del client System "
				+ "(vale para todas las empresas) y se ve al recargar el navegador (Ctrl+Shift+R).",
				"Font size of every field label in data windows. Belongs to the System tenant (applies to every "
				+ "tenant) and shows after a browser reload (Ctrl+Shift+R)."),
			sizeBox);
		refreshLabelSample();
		content.appendChild(windows);

		Div header = section(t("Botones del encabezado", "Header buttons"),
			t("Cada usuario puede cambiar entre claro, oscuro y automático, y entre densidad normal y compacta, "
				+ "con los dos botones junto a su nombre. Esa elección se guarda en su navegador y tiene prioridad "
				+ "sobre el modo oscuro configurado aquí.",
				"Each user can switch between light, dark and automatic, and between normal and compact density, "
				+ "with the two buttons next to their name. The choice is kept in their browser and wins over the "
				+ "dark mode configured here."));
		content.appendChild(header);
		return content;
	}

	/** A clickable card with a small drawing of the login panel and a window in the style colors */
	private Div styleCard(String[] style) {
		String accent = style[4];
		String hero = style[5];
		Div card = new Div();
		card.setSclass("sop-cfg-style");
		card.setAttribute("accent", accent);
		card.setAttribute("hero", hero);
		card.setTooltiptext(t("Acento ", "Accent ") + accent + " · Login " + hero);

		Div mock = new Div();
		mock.setSclass("sop-cfg-style-mock");
		mock.setStyle("--sop-cfg-hero: " + hero + "; --sop-cfg-accent: " + accent + ";");
		Div heroPart = new Div();
		heroPart.setSclass("sop-cfg-style-hero");
		mock.appendChild(heroPart);
		Div window = new Div();
		window.setSclass("sop-cfg-style-window");
		Span tab = new Span();
		tab.setSclass("sop-cfg-style-tab");
		window.appendChild(tab);
		for (int i = 0; i < 2; i++) {
			Span line = new Span();
			line.setSclass("sop-cfg-style-line");
			window.appendChild(line);
		}
		Span button = new Span();
		button.setSclass("sop-cfg-style-button");
		window.appendChild(button);
		mock.appendChild(window);
		card.appendChild(mock);

		Label name = new Label(t(style[0], style[1]));
		name.setSclass("sop-cfg-style-name");
		card.appendChild(name);
		Label hint = new Label(t(style[2], style[3]));
		hint.setSclass("sop-cfg-style-hint");
		card.appendChild(hint);

		card.addEventListener(Events.ON_CLICK, e -> applyStyle(style));
		styleCards.add(card);
		return card;
	}

	private void applyStyle(String[] style) {
		if (!store.isSystem()) {
			status.setValue(t("Los colores son del client System: abrir esta forma con un rol de System para cambiarlos.",
				"Colors belong to the System tenant: open this form with a System role to change them."));
			return;
		}
		accentField.setValue(style[4]);
		heroColor.setValue(style[5]);
		refreshContrast();
		refreshPreview();
		refreshStyleCards();
		status.setValue(t("Estilo \"" + style[0] + "\" aplicado. Pulsar Guardar y recargar el navegador (Ctrl+Shift+R) para verlo.",
			"Style \"" + style[1] + "\" applied. Press Save and reload the browser (Ctrl+Shift+R) to see it."));
	}

	/** Marks the card whose colors match the current fields */
	private void refreshStyleCards() {
		if (accentField == null || heroColor == null)
			return;
		String accent = accentField.getEffectiveValue();
		String hero = heroColor.getEffectiveValue();
		for (Div card : styleCards) {
			boolean current = accent.equalsIgnoreCase((String) card.getAttribute("accent"))
				&& hero.equalsIgnoreCase((String) card.getAttribute("hero"));
			card.setSclass("sop-cfg-style" + (current ? " sop-cfg-style-selected" : "")
				+ (store.isSystem() ? "" : " sop-cfg-style-disabled"));
		}
	}

	private void refreshLabelSample() {
		String size = selected(labelSize);
		labelSample.setStyle("font-size: " + (size.isEmpty() ? "12" : size) + "px;");
	}

	private void refreshContrast() {
		String color = accentField.getEffectiveValue();
		double ratio = ColorField.contrastWithWhite(color);
		String text = t("Contraste con texto blanco: ", "Contrast with white text: ") + String.format("%.1f:1", ratio);
		if (ratio >= 4.5) {
			accentContrast.setValue(text + t(" · cumple WCAG AA", " · meets WCAG AA"));
			accentContrast.setSclass("sop-cfg-contrast");
		} else {
			accentContrast.setValue(text + t(" · bajo: el texto de los botones va a costar leerse (mínimo 4.5:1)",
				" · low: button text will be hard to read (minimum 4.5:1)"));
			accentContrast.setSclass("sop-cfg-contrast sop-cfg-contrast-low");
		}
	}

	/* ------------------------------------------------------------------ */
	/* Dark mode                                                           */
	/* ------------------------------------------------------------------ */

	private Component buildDarkMode() {
		Vlayout content = new Vlayout();
		content.setSclass("sop-cfg-content");
		scopes = store.getThemeScopes();

		Div section = section(t("A quién se le aplica", "Who gets it"),
			t("Cada fila es un registro de Theme Customization de esta empresa. Si a un usuario le corresponden varias "
				+ "filas, se aplica solo la más específica (usuario, después rol, después organización): una fila sin "
				+ "modo oscuro para un rol le quita el modo oscuro de \"Todos\" a ese rol. "
				+ "Los cambios se ven al volver a iniciar sesión.",
				"Each row is a Theme Customization record of this tenant. When several rows match a user only the most "
				+ "specific one applies (user, then role, then organization): a row without dark mode for a role takes "
				+ "the \"Everyone\" dark mode away from that role. Changes show on the next login."));
		scopeList = new Vlayout();
		scopeList.setSclass("sop-cfg-scopes");
		section.appendChild(scopeList);
		renderScopes();

		Div add = new Div();
		add.setSclass("sop-cfg-add");
		Label addLabel = new Label(t("Agregar:", "Add:"));
		addLabel.setSclass("sop-cfg-label");
		add.appendChild(addLabel);
		scopeRoleBox = new Div();
		scopeRole = new Listbox();
		scopeRole.setMold("select");
		// role 0 (System Administrator) can't be targeted: the best match treats it as "any role"
		fillList(scopeRole, "SELECT AD_Role_ID, Name FROM AD_Role WHERE AD_Client_ID=? AND IsActive='Y' AND AD_Role_ID>0 ORDER BY Name", null);
		scopeRoleBox.appendChild(scopeRole);
		boolean hasRoles = scopeRole.getItemCount() > 0;
		scopeType = select(hasRoles
			? new String[][] { { "A", t("Todos", "Everyone") }, { "R", t("Un rol", "A role") }, { "U", t("Un usuario", "A user") } }
			: new String[][] { { "A", t("Todos", "Everyone") }, { "U", t("Un usuario", "A user") } },
			hasRoles ? "R" : "A");
		add.appendChild(scopeType);
		add.appendChild(scopeRoleBox);

		scopeUserBox = new Div();
		try {
			int columnId = MColumn.getColumn_ID("AD_UserDef_Theme", "AD_User_ID");
			MLookup lookup = MLookupFactory.get(Env.getCtx(), getWindowNo(), 0, columnId, DisplayType.Search);
			scopeUser = new WSearchEditor("AD_User_ID", false, false, true, lookup);
			scopeUserBox.appendChild(scopeUser.getComponent());
		} catch (Exception e) {
			log.log(Level.WARNING, "User lookup", e);
		}
		add.appendChild(scopeUserBox);

		Label orgLabel = new Label(t("Organización", "Organization"));
		add.appendChild(orgLabel);
		scopeOrg = new Listbox();
		scopeOrg.setMold("select");
		fillList(scopeOrg, "SELECT AD_Org_ID, Name FROM AD_Org WHERE AD_Client_ID=? AND IsActive='Y' AND IsSummary='N' AND AD_Org_ID>0 ORDER BY Name", "*");
		add.appendChild(scopeOrg);

		Button addButton = new Button();
		addButton.setLabel(t("Agregar con modo oscuro", "Add with dark mode"));
		addButton.addEventListener(Events.ON_CLICK, e -> addScope());
		add.appendChild(addButton);
		scopeType.addEventListener(Events.ON_SELECT, e -> refreshScopeType());
		refreshScopeType();
		section.appendChild(add);
		content.appendChild(section);
		return content;
	}

	private void fillList(Listbox list, String sql, String allLabel) {
		if (allLabel != null)
			list.appendItem(allLabel, "0");
		PreparedStatement pstmt = null;
		ResultSet rs = null;
		try {
			pstmt = DB.prepareStatement(sql, null);
			pstmt.setInt(1, store.getClientId());
			rs = pstmt.executeQuery();
			while (rs.next())
				list.appendItem(rs.getString(2), String.valueOf(rs.getInt(1)));
		} catch (Exception e) {
			log.log(Level.WARNING, sql, e);
		} finally {
			DB.close(rs, pstmt);
		}
		if (list.getItemCount() > 0)
			list.setSelectedIndex(0);
	}

	private void refreshScopeType() {
		String type = selected(scopeType);
		scopeRoleBox.setVisible("R".equals(type));
		scopeUserBox.setVisible("U".equals(type));
	}

	private String describeScope(ThemeScope s) {
		StringBuilder sb = new StringBuilder();
		if (s.userId > 0)
			sb.append(t("Usuario: ", "User: ")).append(MUser.get(Env.getCtx(), s.userId).getName());
		if (s.roleId > 0) {
			if (sb.length() > 0)
				sb.append(" · ");
			sb.append(t("Rol: ", "Role: ")).append(MRole.get(Env.getCtx(), s.roleId).getName());
		}
		if (sb.length() == 0)
			sb.append(t("Todos", "Everyone"));
		return sb.toString();
	}

	private void renderScopes() {
		scopeList.getChildren().clear();
		boolean any = false;
		for (ThemeScope s : scopes) {
			if (s.removed)
				continue;
			any = true;
			Div row = new Div();
			row.setSclass("sop-cfg-scope");
			Div who = new Div();
			who.setSclass("sop-cfg-scope-who");
			who.appendChild(new Label(describeScope(s)));
			String org = s.orgId == 0 ? t("todas las organizaciones", "every organization")
				: MOrg.get(Env.getCtx(), s.orgId).getName();
			Label note = new Label(org
				+ (s.details > 0 ? t(" · también tiene otras personalizaciones (p. ej. el login)", " · also has other customizations (e.g. the login)") : "")
				+ (s.isOtherStylesheet() ? t(" · usa otra hoja de estilo: ", " · uses another stylesheet: ") + s.stylesheet : "")
				+ (s.id == 0 ? t(" · nueva, sin guardar", " · new, not saved") : ""));
			note.setSclass("sop-cfg-help");
			who.appendChild(note);
			row.appendChild(who);

			Checkbox dark = new Checkbox();
			dark.setLabel(t("Modo oscuro", "Dark mode"));
			dark.setChecked(s.dark);
			dark.addEventListener(Events.ON_CHECK, e -> {
				s.dark = dark.isChecked();
				s.changed = true;
			});
			row.appendChild(dark);
			if (s.isOtherStylesheet()) { // not made by this form: the row can only turn dark mode on
				scopeList.appendChild(row);
				continue;
			}

			Toolbarbutton remove = new Toolbarbutton();
			remove.setIconSclass("z-icon-trash");
			remove.setSclass("sop-cfg-remove");
			remove.setTooltiptext(s.details > 0
				? t("Quitar el modo oscuro (el registro se conserva por sus otras personalizaciones)",
					"Remove dark mode (the record is kept for its other customizations)")
				: t("Quitar la fila", "Remove the row"));
			remove.addEventListener(Events.ON_CLICK, e -> {
				if (s.id == 0)
					scopes.remove(s);
				else {
					s.removed = true;
					s.changed = true;
				}
				renderScopes();
			});
			row.appendChild(remove);
			scopeList.appendChild(row);
		}
		if (!any) {
			Label empty = new Label(t("Nadie tiene modo oscuro configurado: todos ven el tema claro (salvo que lo cambien con el botón del encabezado).",
				"Nobody has dark mode configured: everyone gets the light theme (unless they switch with the header button)."));
			empty.setSclass("sop-cfg-help");
			scopeList.appendChild(empty);
		}
	}

	private void addScope() {
		ThemeScope s = new ThemeScope();
		String type = selected(scopeType);
		if ("R".equals(type)) {
			s.roleId = Integer.parseInt(selected(scopeRole).isEmpty() ? "0" : selected(scopeRole));
			if (s.roleId <= 0)
				return;
		} else if ("U".equals(type)) {
			Object value = scopeUser == null ? null : scopeUser.getValue();
			if (!(value instanceof Number) || ((Number) value).intValue() <= 0) {
				Clients.showNotification(t("Elegir un usuario", "Pick a user"), "warning", scopeUserBox, "end_center", 2500);
				return;
			}
			s.userId = ((Number) value).intValue();
		}
		s.orgId = Integer.parseInt(selected(scopeOrg).isEmpty() ? "0" : selected(scopeOrg));
		s.dark = true;
		s.changed = true;
		for (ThemeScope other : scopes) {
			if (other.sameScope(s)) {
				// already listed: bring it back and turn dark mode on
				other.removed = false;
				other.dark = true;
				other.changed = true;
				renderScopes();
				return;
			}
		}
		scopes.add(s);
		renderScopes();
	}

	/* ------------------------------------------------------------------ */
	/* Login                                                               */
	/* ------------------------------------------------------------------ */

	private Component buildLogin() {
		Vlayout content = new Vlayout();
		content.setSclass("sop-cfg-content");
		boolean ro = !store.isSystem();
		if (ro)
			content.appendChild(systemOnlyBanner());

		Div layout = new Div();
		layout.setSclass("sop-cfg-login");
		Vlayout settings = new Vlayout();
		settings.setSclass("sop-cfg-login-settings");

		Div screen = section(t("Pantalla", "Screen"), null);
		modernLogin = new Checkbox();
		modernLogin.setLabel(t("Login en pantalla dividida", "Split-screen login"));
		modernLogin.setChecked(store.isModernLogin());
		modernLogin.setDisabled(ro);
		setting(screen, t("Panel de marca", "Brand panel"),
			t("Suma el panel de marca a la izquierda de la tarjeta de login (crea el registro de Theme Customization "
				+ "del client System). Se oculta en pantallas de menos de 1024px.",
				"Adds the brand panel left of the login card (creates the System tenant Theme Customization record). "
				+ "Hidden on screens narrower than 1024px."),
			modernLogin);
		leftPanel = select(new String[][] {
			{ "Y", t("Visible", "Visible") }, { "H", t("Colapsado", "Collapsed") }, { "I", t("Oculto", "Hidden") } },
			store.getEffectiveSysConfig(ThemeStore.LOGIN_LEFT_PANEL, "Y"));
		leftPanel.setDisabled(ro);
		setting(screen, "APPLICATION_LOGIN_LEFT_PANEL_SHOWN",
			t("Opción estándar de iDempiere para el panel izquierdo del login.", "Standard iDempiere option for the left login panel."),
			leftPanel);
		settings.appendChild(screen);

		Div brand = section(t("Marca", "Brand"), null);
		heroColor = new ColorField(store.getSysConfig(ThemeStore.HERO_COLOR, 0), ThemeStore.DEFAULT_HERO_COLOR);
		heroColor.setDisabled(ro);
		heroColor.setOnChange(() -> {
			refreshPreview();
			refreshStyleCards();
		});
		setting(brand, "SOP_LOGIN_HERO_COLOR",
			t("Color base del panel. El botón de la tarjeta de login usa el mismo color.",
				"Base color of the panel. The login card button uses the same color."),
			heroColor);
		String logoLarge = store.getSysConfig(ThemeStore.LOGO_LARGE, 0);
		String heroLogoWhite = store.getSysConfig(ThemeStore.HERO_LOGO_WHITE, 0);
		logoUrl = new Textbox(Util.isEmpty(logoLarge) ? "" : logoLarge);
		logoUrl.setPlaceholder(t("Logo de iDempiere", "iDempiere logo"));
		logoUrl.setHflex("1");
		logoUrl.setDisabled(ro);
		logoUrl.addEventListener(Events.ON_CHANGE, e -> refreshPreview());
		setting(brand, "ZK_LOGO_LARGE",
			t("Estándar de iDempiere: URL (https://...) o ruta del tema (~./...). Vacío = logo de iDempiere.",
				"Standard iDempiere: URL (https://...) or theme path (~./...). Empty = iDempiere logo."),
			logoUrl);
		logoWhite = select(new String[][] {
			{ "", t("Automático (blanco solo con el logo de iDempiere)", "Automatic (white only with the iDempiere logo)") },
			{ "Y", t("Sí: pintarlo de blanco", "Yes: paint it white") },
			{ "N", t("No: en sus colores, sobre un recuadro blanco", "No: in its own colors, on a white box") } },
			heroLogoWhite == null ? "" : heroLogoWhite.toUpperCase());
		logoWhite.setDisabled(ro);
		logoWhite.addEventListener(Events.ON_SELECT, e -> refreshPreview());
		setting(brand, "SOP_LOGIN_HERO_LOGO_WHITE",
			t("Usar \"Sí\" solo con PNG/SVG de fondo transparente: un fondo opaco queda como un cuadrado blanco.",
				"Use \"Yes\" only with a transparent PNG/SVG: an opaque background turns into a white square."),
			logoWhite);
		settings.appendChild(brand);
		layout.appendChild(settings);

		Vlayout previewBox = new Vlayout();
		previewBox.setSclass("sop-cfg-preview-box");
		Label previewLabel = new Label(t("Vista previa", "Preview"));
		previewLabel.setSclass("sop-cfg-label");
		previewBox.appendChild(previewLabel);
		preview = new Div();
		preview.setSclass("sop-cfg-preview");
		Div brandRow = new Div();
		brandRow.setSclass("sop-cfg-preview-brand");
		previewLogo = new Image();
		brandRow.appendChild(previewLogo);
		previewName = new Label();
		previewName.setSclass("sop-cfg-preview-name");
		brandRow.appendChild(previewName);
		preview.appendChild(brandRow);
		previewTitle = new Label();
		previewTitle.setSclass("sop-cfg-preview-title");
		preview.appendChild(previewTitle);
		Div fakeCards = new Div();
		fakeCards.setSclass("sop-cfg-preview-cards");
		for (int i = 0; i < 3; i++) {
			Span card = new Span();
			card.setSclass("sop-cfg-preview-card");
			fakeCards.appendChild(card);
		}
		preview.appendChild(fakeCards);
		previewBox.appendChild(preview);
		Label previewHelp = new Label(t("Aproximada: el login real se ve en una ventana privada (incógnito) del navegador, sin cerrar esta sesión.",
			"Approximate: open the real login in a private (incognito) browser window, without closing this session."));
		previewHelp.setSclass("sop-cfg-help");
		previewHelp.setMultiline(true);
		previewBox.appendChild(previewHelp);
		layout.appendChild(previewBox);

		content.appendChild(layout);
		return content;
	}

	private void refreshPreview() {
		if (preview == null || heroColor == null)
			return;
		String color = heroColor.getEffectiveValue();
		preview.setStyle("--sop-cfg-hero: " + color + ";");

		String logo = logoUrl.getValue() == null ? "" : logoUrl.getValue().trim();
		boolean stock = logo.isEmpty();
		if (stock)
			logo = ThemeManager.getThemeResource("images/login-logo.png");
		String white = selected(logoWhite);
		boolean paintWhite = white.isEmpty() ? stock : "Y".equals(white);
		previewLogo.setSrc(logo);
		previewLogo.setSclass("sop-cfg-preview-logo" + (paintWhite ? " sop-cfg-preview-logo-white" : " sop-cfg-preview-logo-boxed"));

		String language = Env.getAD_Language(Env.getCtx());
		previewName.setValue(previewText("SOP_LoginHeroName", language));
		previewTitle.setValue(previewText("SOP_LoginHeroTitle", language));
	}

	private String previewText(String key, String language) {
		String[] def = heroText(key);
		Map<String, Textbox> fields = textFields.get(key);
		Checkbox visible = textVisible.get(key);
		if (visible != null && !visible.isChecked())
			return "";
		if (fields != null) {
			Textbox box = fields.get(language);
			if (box == null)
				box = fields.get(Language.getBaseAD_Language());
			if (box != null) {
				String value = box.getValue() == null ? "" : box.getValue().trim();
				if (ThemeStore.HIDDEN.equals(value))
					return "";
				if (!value.isEmpty())
					return value;
			}
		}
		return ThemeStore.defaultText(def, language);
	}

	private static String[] heroText(String key) {
		for (String[] h : ThemeStore.HERO_TEXTS)
			if (h[0].equals(key))
				return h;
		return null;
	}

	/* ------------------------------------------------------------------ */
	/* Login texts                                                         */
	/* ------------------------------------------------------------------ */

	private String textLabel(String key) {
		switch (key) {
		case "SOP_LoginHeroName": return t("Nombre junto al logo", "Name next to the logo");
		case "SOP_LoginHeroSubtitle": return t("Línea debajo del nombre", "Line under the name");
		case "SOP_LoginHeroBadge": return t("Etiqueta chica", "Small badge");
		case "SOP_LoginHeroTitle": return t("Titular", "Headline");
		case "SOP_LoginHeroText": return t("Bajada", "Lead text");
		case "SOP_LoginHeroCard1Title": return t("Tarjeta 1: título", "Card 1: title");
		case "SOP_LoginHeroCard1Text": return t("Tarjeta 1: texto", "Card 1: text");
		case "SOP_LoginHeroCard2Title": return t("Tarjeta 2: título", "Card 2: title");
		case "SOP_LoginHeroCard2Text": return t("Tarjeta 2: texto", "Card 2: text");
		case "SOP_LoginHeroCard3Title": return t("Tarjeta 3: título", "Card 3: title");
		case "SOP_LoginHeroCard3Text": return t("Tarjeta 3: texto", "Card 3: text");
		default: return key;
		}
	}

	private Component buildTexts() {
		Vlayout content = new Vlayout();
		content.setSclass("sop-cfg-content");
		boolean ro = !store.isSystem();
		if (ro)
			content.appendChild(systemOnlyBanner());

		Div section = section(t("Panel de marca del login", "Login brand panel"),
			t("Un texto por idioma del sistema; el panel usa el idioma elegido en el login y cambia con él. Vacío = texto por defecto. "
				+ "Desmarcar \"Visible\" oculta el elemento (se guarda como \"-\"). Una tarjeta sin título ni texto no se "
				+ "muestra. Los cambios se ven al recargar el login, sin Reinicia Cache.",
				"One text per system language; the panel uses the language picked on the login and follows it. Empty = default text. Unticking "
				+ "\"Visible\" hides the element (stored as \"-\"). A card with no title and no text is not shown. Changes "
				+ "show when the login page is reloaded, no cache reset needed."));

		languages = store.getLanguages();
		Map<String, Map<String, String>> stored = store.getHeroTexts(languages);

		Div grid = new Div();
		grid.setSclass("sop-cfg-texts");
		grid.setStyle("--sop-cfg-text-cols: " + languages.size() + ";");
		Div head = new Div();
		head.setSclass("sop-cfg-texts-row sop-cfg-texts-head");
		head.appendChild(new Label(t("Elemento", "Element")));
		for (String name : languages.values())
			head.appendChild(new Label(name));
		head.appendChild(new Label(t("Visible", "Visible")));
		grid.appendChild(head);

		for (String[] h : ThemeStore.HERO_TEXTS) {
			String key = h[0];
			Map<String, String> values = stored.get(key);
			boolean hidden = values != null && ThemeStore.HIDDEN.equals(values.get(Language.getBaseAD_Language()));
			Div row = new Div();
			row.setSclass("sop-cfg-texts-row");
			Div name = new Div();
			Label l = new Label(textLabel(key));
			l.setSclass("sop-cfg-label");
			name.appendChild(l);
			Label k = new Label(key);
			k.setSclass("sop-cfg-help sop-cfg-key");
			name.appendChild(k);
			row.appendChild(name);

			Map<String, Textbox> fields = new HashMap<String, Textbox>();
			for (String language : languages.keySet()) {
				String def = ThemeStore.defaultText(h, language);
				String value = values == null ? "" : values.get(language);
				if (value == null || value.equals(def) || hidden)
					value = "";
				Textbox box = new Textbox(value);
				box.setPlaceholder(def);
				box.setHflex("1");
				if (key.endsWith("Text")) {
					box.setMultiline(true);
					box.setRows(2);
				}
				box.setDisabled(ro || hidden);
				box.addEventListener(Events.ON_CHANGE, e -> refreshPreview());
				fields.put(language, box);
				row.appendChild(box);
			}
			textFields.put(key, fields);

			Checkbox visible = new Checkbox();
			visible.setChecked(!hidden);
			visible.setDisabled(ro);
			visible.addEventListener(Events.ON_CHECK, e -> {
				for (Textbox box : fields.values())
					box.setDisabled(!visible.isChecked());
				refreshPreview();
			});
			textVisible.put(key, visible);
			row.appendChild(visible);
			grid.appendChild(row);
		}
		section.appendChild(grid);

		if (!ro) {
			Button defaults = new Button();
			defaults.setLabel(t("Volver a los textos por defecto", "Back to the default texts"));
			defaults.addEventListener(Events.ON_CLICK, e -> {
				for (String key : textFields.keySet()) {
					textVisible.get(key).setChecked(true);
					for (Textbox box : textFields.get(key).values()) {
						box.setValue("");
						box.setDisabled(false);
					}
				}
				refreshPreview();
			});
			section.appendChild(defaults);
		}
		content.appendChild(section);
		return content;
	}

	/* ------------------------------------------------------------------ */
	/* Dashboard                                                           */
	/* ------------------------------------------------------------------ */

	private Component buildDashboard() {
		Vlayout content = new Vlayout();
		content.setSclass("sop-cfg-content");
		Div section = section(t("Gadgets del plugin", "Plugin gadgets"),
			t("Dados de alta en Dashboard Content para todos los usuarios de esta empresa. Cada usuario los puede mover o "
				+ "cerrar desde su dashboard. Aparecen al volver a iniciar sesión.",
				"Registered in Dashboard Content for every user of this tenant. Each user can move or close them from "
				+ "their dashboard. They show on the next login."));
		String[][] descriptions = {
			{ t("Pedidos de venta de hoy, facturado del mes, pedidos por entregar y actividades pendientes.",
				"Today's sales orders, invoiced this month, orders to deliver and pending activities.") },
			{ t("Últimos documentos sin completar. Un clic abre el documento.",
				"Latest documents not completed yet. A click opens the document.") },
			{ t("Las metas de Performance como barras de progreso.", "Performance goals as progress bars.") },
		};
		for (int i = 0; i < ThemeStore.GADGETS.length; i++) {
			Object[] g = ThemeStore.GADGETS[i];
			int state = store.getGadgetState((String) g[0]);
			Checkbox check = new Checkbox();
			check.setLabel(t("Activo", "Active"));
			check.setChecked(state > 0);
			if (state == 2) {
				check.setDisabled(true);
				check.setTooltiptext(t("Dado de alta en System para todas las empresas", "Registered in System for every tenant"));
			}
			gadgetChecks.add(check);
			setting(section, (String) (es ? g[1] : g[2]),
				descriptions[i][0] + "  (" + g[0] + ")" + (state == 2 ? t("  ·  dado de alta en System", "  ·  registered in System") : ""),
				check);
		}
		content.appendChild(section);
		return content;
	}

	/* ================================================================== */
	/* Save                                                               */
	/* ================================================================== */

	private void save() {
		boolean system = store.isSystem();
		if (system) {
			if (!accentField.isValid() || !heroColor.isValid()) {
				Dialog.error(getWindowNo(), "Error", t("Los colores van en hexadecimal: #RGB o #RRGGBB.",
					"Colors go in hex: #RGB or #RRGGBB."));
				return;
			}
		}

		Trx trx = Trx.get(Trx.createTrxName("SOPTheme"), true);
		String trxName = trx.getTrxName();
		try {
			if (system) {
				store.setSysConfig(ThemeStore.ACCENT_COLOR, accentField.getValue(),
					"Soropeza Theme: accent color (hex #RGB or #RRGGBB, empty = default blue)", "S", trxName);
				store.setSysConfig(ThemeStore.LABEL_FONT_SIZE, selected(labelSize),
					"Soropeza Theme: font size in px of the field labels (11-16, empty = theme default)", "S", trxName);
				store.setSysConfig(ThemeStore.HERO_COLOR, heroColor.getValue(),
					"Soropeza Theme: base color of the login brand panel (hex #RGB or #RRGGBB)", "S", trxName);
				store.setSysConfig(ThemeStore.HERO_LOGO_WHITE, selected(logoWhite),
					"Soropeza Theme: Y/N paint the login brand panel logo white", "S", trxName);
				store.setSysConfig(ThemeStore.LOGO_LARGE, logoUrl.getValue(),
					"Large logo (login)", "S", trxName);
				if (!selected(leftPanel).equals(store.getEffectiveSysConfig(ThemeStore.LOGIN_LEFT_PANEL, "Y")))
					store.setSysConfig(ThemeStore.LOGIN_LEFT_PANEL, selected(leftPanel),
						"Login left panel: Y shown, H collapsed, I hidden", "S", trxName);
				store.setModernLogin(modernLogin.isChecked(), t("Login moderno", "Modern login"), trxName);

				String base = Language.getBaseAD_Language();
				for (String[] h : ThemeStore.HERO_TEXTS) {
					boolean visible = textVisible.get(h[0]).isChecked();
					Map<String, String> byLanguage = new HashMap<String, String>();
					for (Map.Entry<String, Textbox> e : textFields.get(h[0]).entrySet()) {
						String value = e.getValue().getValue() == null ? "" : e.getValue().getValue().trim();
						if (!visible)
							value = ThemeStore.HIDDEN;
						else if (value.isEmpty())
							value = ThemeStore.defaultText(h, e.getKey());
						byLanguage.put(e.getKey(), value);
					}
					if (!byLanguage.containsKey(base))
						byLanguage.put(base, ThemeStore.defaultText(h, base));
					store.setHeroText(h, byLanguage, trxName);
				}
			}

			// only when changed, so saving does not pin a tenant value over the System default
			String labelAbove = labelAboveInput.isChecked() ? "Y" : "N";
			if (!labelAbove.equalsIgnoreCase(store.getEffectiveSysConfig(ThemeStore.LABEL_ABOVE_INPUT, "N")))
				store.setSysConfig(ThemeStore.LABEL_ABOVE_INPUT, labelAbove,
					"Y/N - Define that label of AD window field is positioned above the input field instead of to the left.",
					"C", trxName);

			for (ThemeScope s : scopes)
				if (s.changed)
					store.saveThemeScope(s, t("Modo oscuro", "Dark mode"), trxName);

			for (int i = 0; i < ThemeStore.GADGETS.length; i++) {
				Checkbox check = gadgetChecks.get(i);
				if (check.isDisabled())
					continue;
				Object[] g = ThemeStore.GADGETS[i];
				store.setGadget(g, check.isChecked(), trxName);
			}

			trx.commit(true);
		} catch (Exception e) {
			trx.rollback();
			log.log(Level.SEVERE, "Save theme configuration", e);
			Dialog.error(getWindowNo(), "SaveError", e.getLocalizedMessage());
			return;
		} finally {
			trx.close();
		}
		ThemeStore.resetCaches();
		build();
		status.setValue(t("Guardado. Color de acento: al recargar el navegador (Ctrl+Shift+R). Modo oscuro y gadgets: al volver a iniciar sesión.",
			"Saved. Accent color: after a browser reload (Ctrl+Shift+R). Dark mode and gadgets: on the next login."));
		Clients.showNotification(t("Configuración guardada", "Configuration saved"), "info", status, "top_right", 2500);
	}

	/* ================================================================== */
	/* Color field                                                         */
	/* ================================================================== */

	/** Hex text box with a swatch, preset colors and a reset button */
	static class ColorField extends Hlayout {
		private static final long serialVersionUID = 1L;
		private final Textbox text = new Textbox();
		private final Div swatch = new Div();
		private final String defaultValue;
		private final Div presets = new Div();
		private final Toolbarbutton reset = new Toolbarbutton();
		private Runnable onChange;

		ColorField(String value, String defaultValue) {
			this.defaultValue = defaultValue;
			setSclass("sop-cfg-color");
			setValign("middle");
			swatch.setSclass("sop-cfg-swatch");
			appendChild(swatch);
			text.setValue(value == null ? "" : value);
			text.setPlaceholder(defaultValue);
			text.setMaxlength(7);
			text.setCols(9);
			text.addEventListener(Events.ON_CHANGE, e -> changed());
			appendChild(text);
			presets.setSclass("sop-cfg-presets");
			for (String color : PRESETS) {
				Span p = new Span();
				p.setSclass("sop-cfg-preset");
				p.setStyle("background:" + color);
				p.setTooltiptext(color);
				p.addEventListener(Events.ON_CLICK, e -> {
					if (text.isDisabled())
						return;
					text.setValue(color);
					changed();
				});
				presets.appendChild(p);
			}
			appendChild(presets);
			reset.setIconSclass("z-icon-undo");
			reset.setTooltiptext("Default " + defaultValue);
			reset.addEventListener(Events.ON_CLICK, e -> {
				text.setValue("");
				changed();
			});
			appendChild(reset);
			paint();
		}

		void setOnChange(Runnable onChange) {
			this.onChange = onChange;
		}

		void setDisabled(boolean disabled) {
			text.setDisabled(disabled);
			reset.setDisabled(disabled);
			presets.setSclass(disabled ? "sop-cfg-presets sop-cfg-presets-disabled" : "sop-cfg-presets");
		}

		/** Sets the value without firing the change callback */
		void setValue(String value) {
			text.setValue(value == null ? "" : value);
			paint();
		}

		/** @return the typed value, "" for the default */
		String getValue() {
			return text.getValue() == null ? "" : text.getValue().trim();
		}

		boolean isValid() {
			return getValue().isEmpty() || ThemeStore.isHexColor(getValue());
		}

		String getEffectiveValue() {
			return isValid() && !getValue().isEmpty() ? getValue() : defaultValue;
		}

		private void changed() {
			paint();
			if (onChange != null)
				onChange.run();
		}

		private void paint() {
			swatch.setStyle("background:" + getEffectiveValue());
			text.setSclass(isValid() ? "sop-cfg-hex" : "sop-cfg-hex sop-cfg-invalid");
		}

		/** WCAG contrast ratio of a hex color against white */
		static double contrastWithWhite(String hex) {
			if (!ThemeStore.isHexColor(hex))
				return 21;
			String h = hex.trim().substring(1);
			if (h.length() == 3)
				h = "" + h.charAt(0) + h.charAt(0) + h.charAt(1) + h.charAt(1) + h.charAt(2) + h.charAt(2);
			double r = channel(Integer.parseInt(h.substring(0, 2), 16));
			double g = channel(Integer.parseInt(h.substring(2, 4), 16));
			double b = channel(Integer.parseInt(h.substring(4, 6), 16));
			double luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b;
			return 1.05 / (luminance + 0.05);
		}

		private static double channel(int c) {
			double s = c / 255.0;
			return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
		}
	}
}
