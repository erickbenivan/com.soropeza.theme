<%@ taglib uri="http://www.zkoss.org/dsp/web/core" prefix="c" %>
<%@ taglib uri="http://www.idempiere.org/dsp/web/util" prefix="u" %>
<%--
  Soropeza Theme for iDempiere (com.soropeza.theme)

  Included by iceblue_c/css/theme.css.dsp after every other fragment, so it only
  needs to override variables and a handful of selectors.

  Layers:
    1. --sop-* design tokens (the only place with literal colors).
    2. Mapping of the ZK (--zk-*) and iDempiere (--zk-*) variables onto the tokens.
    3. Component refinements that variables can't express.

  The dark variant (css/modern-dark.css.dsp) only redefines the --sop-* tokens, so
  every rule below works in both variants.
--%>

<%-- ===================================================================== --%>
<%-- 1. Design tokens                                                       --%>
<%-- ===================================================================== --%>
:root {
	<%-- no system-ui: on Ubuntu it resolves to a font that drops "_" at 13px (C_Order shows as "C Order") --%>
	--sop-font-family: "Inter", "Segoe UI Variable Text", "Segoe UI", -apple-system, BlinkMacSystemFont, "Noto Sans", Roboto, "Helvetica Neue", Arial, sans-serif, "Apple Color Emoji", "Segoe UI Emoji";

	--sop-accent: #2563eb;
	--sop-accent-hover: #1d4ed8;
	--sop-accent-active: #1e40af;
	--sop-accent-text: #2563eb;
	--sop-on-accent: #ffffff;
	--sop-accent-soft: #eef3fe;
	--sop-accent-selected: #dce7fd;
	--sop-focus-ring: 0 0 0 3px rgba(37, 99, 235, 0.20);

	--sop-bg: #f3f5f8;
	--sop-surface: #ffffff;
	--sop-surface-2: #f8f9fb;
	--sop-surface-3: #f1f3f6;
	--sop-row-stripe: #fafbfc;
	--sop-border: #e3e7ed;
	--sop-border-strong: #cdd3dc;

	--sop-text: #1f2633;
	--sop-text-muted: #5a6474;
	--sop-text-subtle: #667080; <%-- 4.5:1 on every surface (WCAG AA) --%>

	--sop-danger: #d92d20;
	--sop-danger-soft: #fef3f2;
	--sop-warning: #b54708;
	--sop-warning-soft: #fffaeb;
	--sop-success: #067647;
	--sop-success-soft: #ecfdf3;
	--sop-highlight: #fff4c2;

	--sop-scroll-thumb: #c4cad3;
	--sop-scroll-thumb-hover: #a3abb8;
	--sop-tooltip-bg: #1f2633;
	--sop-tooltip-text: #ffffff;
	--sop-mask: rgba(15, 23, 42, 0.32);

	--sop-shadow-sm: 0 1px 2px rgba(16, 24, 40, 0.05);
	--sop-shadow-md: 0 4px 12px rgba(16, 24, 40, 0.08), 0 1px 3px rgba(16, 24, 40, 0.06);
	--sop-shadow-lg: 0 16px 40px rgba(16, 24, 40, 0.16), 0 2px 6px rgba(16, 24, 40, 0.08);

	--sop-radius-sm: 4px;
	--sop-radius: 6px;
	--sop-radius-lg: 10px;
}

<%-- Optional accent from SysConfig SOP_THEME_ACCENT_COLOR (System tenant, set from the Theme
     Configuration form). The tuned palette above stays as is unless the value is a plain hex
     color (#RGB or #RRGGBB, checked char by char: DSP has no regex); the other accent shades are
     derived from it. --%>
<c:set var="sopAccent" value="${c:trim(u:sysConfig('SOP_THEME_ACCENT_COLOR', ''))}"/>
<c:set var="sopAccentOk" value="${c:startsWith(sopAccent, '#') and (c:length(sopAccent) == 7 or c:length(sopAccent) == 4)}"/>
<c:if test="${sopAccentOk}"><c:forEach var="i" begin="1" end="${c:length(sopAccent) - 1}"><c:if test="${c:indexOf('0123456789abcdefABCDEF', c:substring(sopAccent, i, i + 1)) < 0}"><c:set var="sopAccentOk" value="${false}"/></c:if></c:forEach></c:if>
<c:if test="${sopAccentOk}">
:root {
	--sop-accent: ${sopAccent};
	--sop-accent-hover: color-mix(in srgb, ${sopAccent} 88%, #000000);
	--sop-accent-active: color-mix(in srgb, ${sopAccent} 74%, #000000);
	--sop-accent-text: color-mix(in srgb, ${sopAccent} 88%, #000000);
	--sop-accent-soft: color-mix(in srgb, ${sopAccent} 8%, #ffffff);
	--sop-accent-selected: color-mix(in srgb, ${sopAccent} 16%, #ffffff);
	--sop-focus-ring: 0 0 0 3px color-mix(in srgb, ${sopAccent} 20%, transparent);
}
</c:if>

<%-- Optional field label size from SysConfig SOP_THEME_LABEL_FONT_SIZE (System tenant): only the
     whitelisted values reach the CSS. The rules that use it are at the end of section 5. --%>
<c:set var="sopLabelSize" value="${c:trim(u:sysConfig('SOP_THEME_LABEL_FONT_SIZE', ''))}"/>
<c:set var="sopLabelSizeOk" value="${sopLabelSize == '11' or sopLabelSize == '12' or sopLabelSize == '13' or sopLabelSize == '14' or sopLabelSize == '15' or sopLabelSize == '16'}"/>

<%-- ===================================================================== --%>
<%-- 2. Variable mapping                                                    --%>
<%-- ===================================================================== --%>
:root {
	<%-- typography --%>
	--zk-base-font-size: 13px;
	--zk-base-title-font-family: var(--sop-font-family);
	--zk-base-content-font-family: var(--sop-font-family);
	--zk-screen-font-size-x-large: 14px;
	--zk-screen-font-size-large: 13px;
	--zk-screen-font-size-medium: 13px;
	--zk-screen-font-size-small: 12px;

	<%-- ZK palette --%>
	--zk-color-primary: var(--sop-accent);
	--zk-color-primary-dark: var(--sop-accent-active);
	--zk-color-primary-light: var(--sop-accent-hover);
	--zk-color-primary-lighter: var(--sop-accent-soft);
	--zk-color-accent: var(--sop-accent);
	--zk-color-accent3: var(--sop-tooltip-bg);
	--zk-color-background1: var(--sop-surface-2);
	--zk-color-background3: var(--sop-surface);
	--zk-color-grey-dark: var(--sop-border-strong);
	--zk-color-grey-light: var(--sop-border);
	--zk-color-grey-lighter: var(--sop-surface-3);
	--zk-text-color-default: var(--sop-text);
	--zk-text-color-light: var(--sop-text-muted);
	--zk-text-color-lighter: var(--sop-text-subtle);
	--zk-text-color-default3: var(--sop-on-accent);
	--zk-text-color-active: var(--sop-accent-text);

	--zk-base-border-radius: var(--sop-radius);
	--zk-border-radius-large: var(--sop-radius-lg);
	--zk-border-radius-small: var(--sop-radius-sm);

	<%-- states --%>
	--zk-hover-background-color: var(--sop-accent-soft);
	--zk-selected-background-color: var(--sop-accent-selected);
	--zk-selected-hover-background-color: var(--sop-accent-selected);
	--zk-selected-focus-background-color: var(--sop-accent-selected);
	--zk-focus-border-color: var(--sop-accent);
	--zk-checked-background-color: var(--sop-surface);
	--zk-mask-background-color: var(--sop-surface);
	--zk-errorbox-background-color: var(--sop-danger-soft);
	--zk-inputgroup-text-background-color: var(--sop-surface-3);
	--zk-searchbox-popup-background-color: var(--sop-surface);
	--zk-rangeslider-empty-background-color: var(--sop-surface);

	<%-- grids / listboxes (ZK "mesh") --%>
	--zk-mesh-title-color: var(--sop-text-muted);
	--zk-mesh-title-background-color: var(--sop-surface-2);
	--zk-mesh-title-hover-color: var(--sop-text);
	--zk-mesh-title-hover-background-color: var(--sop-surface-3);
	--zk-mesh-title-active-color: var(--sop-text);
	--zk-mesh-title-active-background-color: var(--sop-accent-selected);
	--zk-mesh-title-border-color: var(--sop-border);
	--zk-mesh-content-border-color: var(--sop-border);
	--zk-mesh-stripe-background-color: var(--sop-row-stripe);
	--zk-mesh-foot-background-color: var(--sop-surface-2);
	--zk-mesh-focus-box-shadow-color: var(--sop-accent);
	--zk-mesh-title-focus-box-shadow-color: var(--sop-accent);
	--zk-mesh-cell-focus-box-shadow-color: transparent;

	<%-- inputs --%>
	<%-- keep the compact 24px height, but leave room for descenders at 13px --%>
	--zk-input-padding: 2px 8px;
	--zk-input-line-height: 18px;
	--zk-input-border-color: var(--sop-border-strong);
	--zk-input-hover-border-color: var(--sop-text-subtle);
	--zk-input-focus-border-color: var(--sop-accent);
	--zk-input-border-radius: var(--sop-radius);
	--zk-input-background-color: var(--sop-surface);
	--zk-input-readonly-background-color: var(--sop-surface-3);
	--zk-input-disable-background-color: var(--sop-surface-3);

	<%-- buttons --%>
	--zk-button-background-color: var(--sop-accent);
	--zk-button-hover-background-color: var(--sop-accent-hover);
	--zk-button-active-background-color: var(--sop-accent-active);
	--zk-button-focus-background-color: var(--sop-accent);
	--zk-button-focus-border-color: var(--sop-accent-active);
	--zk-button-border-width: 1px;
	--zk-button-disable-background-color: var(--sop-surface-3);

	<%-- containers --%>
	--zk-container-background: var(--sop-surface);
	--zk-container-border-color: var(--sop-border);
	--zk-splitter-background-color: var(--sop-bg);
	--zk-paging-background-color: var(--sop-surface-2);
	--zk-scrollbar-background-color: transparent;
	--zk-scrollbar-bar-background-color: var(--sop-scroll-thumb);
	--zk-scrollbar-bar-hover-background: var(--sop-scroll-thumb-hover);

	<%-- iDempiere theme variables (iceblue_c/css/theme.css.dsp) --%>
	--zk-body-background-color: var(--sop-bg);
	--zk-body-text-color: var(--sop-text);
	--zk-frozen-background-color: var(--sop-surface);
	--zk-toolbar-button-checked-color: var(--sop-accent-text);
	--zk-toolbar-button-checked-background-color: var(--sop-accent-soft);

	--zk-adwindow-status-background-color: var(--sop-surface);
	--zk-adwindow-docstatus-error-color: var(--sop-danger);
	--zk-adwindow-breadcrumb-background-color: var(--sop-surface);
	--zk-adwindow-breadcrumb-border-color: var(--sop-border);
	--zk-adwindow-detailpane-grid-south-background-color: var(--sop-surface);
	--zk-adwindow-sub-tab-border-color: var(--sop-border-strong);
	--zk-adwindow-activity-card-border-color: var(--sop-border);
	--zk-adwindow-mobile-overflow-active-background-color: var(--sop-surface-3);

	--zk-appmenu-link-color: var(--sop-text);
	--zk-appmenu-link-hover-background-color: var(--sop-accent-soft);
	--zk-appmenu-link-hover-color: var(--sop-text);
	--zk-appmenu-search-toggle-border-color: var(--sop-border-strong);
	--zk-appmenu-highlight-background-color: var(--sop-highlight);

	--zk-borderlayout-collapsed-hover-shadow-color: transparent;
	--zk-borderlayout-slide-shadow-color: var(--sop-border);
	--zk-borderlayout-collapsed-background-color: var(--sop-surface-2);
	--zk-borderlayout-splitter-button-color: var(--sop-text-subtle);
	--zk-borderlayout-splitter-background-color: var(--sop-bg);

	--zk-button-os-hover-color: var(--sop-text);
	--zk-button-os-hover-background-color: var(--sop-surface-3);
	--zk-button-focus-border-color-local: var(--sop-accent);
	--zk-button-sorttab-shadow-color: transparent;
	--zk-button-sorttab-color: var(--sop-text);
	--zk-button-sorttab-border-color: var(--sop-border-strong);
	--zk-button-sorttab-text-shadow-color: transparent;
	--zk-button-cancel-background-color: var(--sop-surface);
	--zk-button-cancel-color: var(--sop-text);
	--zk-button-cancel-hover-background-color: var(--sop-surface-3);
	--zk-button-cancel-hover-color: var(--sop-text);
	--zk-button-disabled-icon-color: var(--sop-text-subtle);
	--zk-button-ok-icon-color: var(--sop-on-accent);

	--zk-desktop-header-background-color: var(--sop-surface);
	--zk-desktop-header-border-color: var(--sop-border);
	--zk-desktop-header-hover-background-color: var(--sop-surface-3);
	--zk-desktop-header-hover-color: var(--sop-text);
	--zk-desktop-tab-toolbar-hover-background-color: var(--sop-surface-3);
	--zk-desktop-tab-toolbar-hover-shadow-color: transparent;
	--zk-desktop-column-border-color: var(--sop-border);
	--zk-desktop-column-background-color: var(--sop-bg);
	--zk-desktop-toolbar-icon-color: var(--sop-text-muted);

	--zk-drill-window-field-color: var(--sop-text-muted);

	--zk-field-editor-button-icon-color: var(--sop-text-muted);
	<%-- iceblue_c uses this one for every icon inside a filled z-button, not only on hover --%>
	--zk-field-editor-button-hover-icon-color: var(--sop-on-accent);
	--zk-field-editor-chosenbox-focus-background-color: var(--sop-surface);
	--zk-field-editor-chosenbox-focus-border-color: var(--sop-accent);
	--zk-field-editor-grid-combobox-focus-button-border-color: var(--sop-accent);
	--zk-field-editor-image-border-color: var(--sop-border);
	--zk-field-editor-html-border-color: var(--sop-border);
	--zk-field-editor-html-hover-border-color: var(--sop-border-strong);
	--zk-field-editor-mandatory-border-color: var(--sop-danger);
	--zk-field-editor-mandatory-label-color: var(--sop-danger);
	--zk-field-editor-action-hover-background-color: var(--sop-accent-soft);
	--zk-field-editor-fullsize-image-border-color: var(--sop-border);
	--zk-field-editor-fullsize-image-background-color: var(--sop-surface-2);

	--zk-find-window-popup-background-color: var(--sop-surface);
	--zk-find-window-menu-text-color: var(--sop-text);
	--zk-find-window-item-hover-gradient-start-color: var(--sop-accent-soft);
	--zk-find-window-item-hover-gradient-end-color: var(--sop-accent-soft);
	--zk-find-window-delete-hover-gradient-start-color: var(--sop-danger-soft);
	--zk-find-window-delete-hover-gradient-end-color: var(--sop-danger-soft);
	--zk-find-window-item-active-background-color: var(--sop-accent-selected);
	--zk-find-window-item-separator-border-color: var(--sop-border);
	--zk-find-window-delete-text-color: var(--sop-danger);
	--zk-find-window-delete-hover-text-color: var(--sop-danger);
	--zk-find-window-separator-gradient-mid-color: var(--sop-border);
	--zk-find-window-checkbox-checked-color: var(--sop-accent);

	--zk-font-icons-error-message-color: var(--sop-danger);
	--zk-font-icons-exclamation-message-color: var(--sop-warning);
	--zk-font-icons-info-message-color: var(--sop-accent-text);
	--zk-font-icons-question-message-color: var(--sop-success);

	--zk-form-busy-dialog-label-color: var(--sop-text);
	--zk-form-status-border-color: var(--sop-border);

	--zk-gadget-panel-header-border-color: var(--sop-border);
	--zk-gadget-panel-icon-color: var(--sop-text-subtle);
	--zk-gadget-panel-icon-hover-color: var(--sop-text);
	--zk-gadget-dashboard-widget-border-color: var(--sop-border);
	--zk-gadget-recent-item-text-color: var(--sop-text);
	--zk-gadget-recent-item-hover-background-color: var(--sop-accent-soft);
	--zk-gadget-views-button-hover-text-color: var(--sop-accent-text);
	--zk-gadget-mandatory-process-background-color: var(--sop-danger);
	--zk-gadget-performance-indicator-background-color: var(--sop-surface-2);
	--zk-gadget-performance-indicator-border-color: var(--sop-border);
	--zk-gadget-performance-title-background-color: var(--sop-surface-3);
	--zk-gadget-favorite-button-border-color: var(--sop-border-strong);
	--zk-gadget-help-popup-background-color: var(--sop-tooltip-bg);
	--zk-gadget-help-popup-text-color: var(--sop-tooltip-text);

	--zk-grid-header-background-color: var(--sop-surface-2);
	--zk-grid-header-border-color: var(--sop-border);
	--zk-grid-row-indicator-color: var(--sop-accent-text);
	--zk-grid-highlight-background-color: var(--sop-accent-selected);
	--zk-grid-body-background-color: var(--sop-surface);
	--zk-grid-content-text-color: var(--sop-text);
	--zk-grid-content-hover-text-color: var(--sop-text);
	--zk-grid-sort-active-background-color: var(--sop-accent-selected);
	--zk-grid-row-cell-border-color: var(--sop-border);

	--zk-group-row-background-color: var(--sop-surface);
	--zk-group-header-text-color: var(--sop-text);
	--zk-group-inner-background-color: var(--sop-surface);
	--zk-group-list-header-border-color: var(--sop-border);

	--zk-help-window-title-color: var(--sop-text);
	--zk-help-window-tabs-color: var(--sop-accent-text);
	--zk-help-window-content-border-color: var(--sop-border);
	--zk-help-window-tab-header-background-color: var(--sop-surface-2);
	--zk-help-window-tab-name-color: var(--sop-text);
	--zk-help-window-fields-color: var(--sop-accent-text);
	--zk-help-window-content-link-color: var(--sop-accent-text);
	--zk-help-window-left-link-color: var(--sop-text);
	--zk-help-window-row-hover-background-color: var(--sop-surface-3);

	--zk-info-window-panel-background-color: var(--sop-surface-2);

	--zk-input-element-attachment-border-color: var(--sop-border);
	--zk-input-element-attachment-background-color: var(--sop-surface-2);
	--zk-input-element-combobox-disabled-color: var(--sop-text-muted);
	--zk-input-element-combobox-text-disabled-background-color: var(--sop-surface-3);
	--zk-input-element-focus-background-color: var(--sop-surface);
	--zk-input-element-readonly-background-color: var(--sop-surface-3);
	--zk-input-element-disabled-color: var(--sop-text-muted);
	--zk-input-element-border-color: var(--sop-border-strong);
	--zk-input-element-datebox-button-color: var(--sop-text-muted);
	--zk-input-element-hover-background-color: var(--sop-accent-soft);
	--zk-input-element-hover-icon-color: var(--sop-accent-text);
	--zk-input-element-checkbox-focus-border-color: var(--sop-accent);
	--zk-input-element-checkbox-focus-color: var(--sop-accent);
	--zk-input-element-label-color: var(--sop-text);

	--zk-login-window-background-color: var(--sop-bg);
	--zk-login-box-background-color: var(--sop-surface);
	--zk-login-header-text-color: var(--sop-text);
	--zk-login-label-color: var(--sop-text-muted);
	--zk-login-side-panel-background-color: var(--sop-surface);

	--zk-menu-tree-disabled-color: var(--sop-text-subtle);
	--zk-menu-tree-disabled-border-color: var(--sop-border);

	--zk-parameter-process-bottom-border-color: var(--sop-border);
	--zk-parameter-process-placeholder-color: var(--sop-surface);

	--zk-toolbar-popup-window-border-color: var(--sop-border);
	--zk-toolbar-popup-arrow-shadow-color: rgba(16, 24, 40, 0.12);
	--zk-toolbar-popup-arrow-background-color: var(--sop-surface);

	--zk-toolbar-depressed-border-color: var(--sop-accent);
	--zk-toolbar-depressed-background-color: var(--sop-accent-soft);
	--zk-toolbar-button-text-color: var(--sop-text-muted);
	--zk-toolbar-button-focus-text-color: var(--sop-accent-text);
	--zk-toolbar-button-focus-background-color: var(--sop-accent-soft);

	--zk-tree-cell-text-color: var(--sop-text);
	--zk-tree-moveitem-inset-border-shadow-color: var(--sop-border);
	--zk-tree-moveitem-inset-shadow-color: var(--sop-border-strong);

	--zk-window-modal-background-color: var(--sop-surface);
	--zk-window-header-color: var(--sop-text);
	--zk-window-embedded-header-color: var(--sop-text);
	--zk-window-dialog-footer-background-color: var(--sop-surface-2);
	--zk-window-dialog-footer-shadow-color: transparent;
	--zk-window-quickform-readonly-color: var(--sop-text-muted);
	--zk-window-quickform-current-row-border-color: var(--sop-accent);
}

<%-- ===================================================================== --%>
<%-- 3. Component refinements                                               --%>
<%-- ===================================================================== --%>

<%-- base --%>
html, body {
	-webkit-font-smoothing: antialiased;
	-moz-osx-font-smoothing: grayscale;
}
::selection {
	background: var(--sop-accent-selected);
	color: var(--sop-text);
}
* {
	scrollbar-color: var(--sop-scroll-thumb) transparent;
	scrollbar-width: thin;
}
::-webkit-scrollbar {
	width: 10px;
	height: 10px;
}
::-webkit-scrollbar-track {
	background: transparent;
}
::-webkit-scrollbar-thumb {
	background-color: var(--sop-scroll-thumb);
	border-radius: 10px;
	border: 2px solid transparent;
	background-clip: content-box;
}
::-webkit-scrollbar-thumb:hover {
	background-color: var(--sop-scroll-thumb-hover);
}
a, .z-a {
	color: var(--sop-accent-text);
}

<%-- header bar: flat, white, thin bottom border (also overrides ZK_DESKTOP_HEADER_BACKGROUND_COLOR) --%>
.desktop-north {
	box-shadow: var(--sop-shadow-sm);
	z-index: 2;
}
.desktop-header {
	background-color: var(--zk-desktop-header-background-color);
}
.desktop-user-panel .z-toolbarbutton,
.desktop-header-username {
	border-radius: var(--sop-radius);
}
.desktop-header-username {
	font-weight: 600;
	color: var(--sop-text);
}
.global-search-box.z-bandbox > input.z-bandbox-input {
	background-color: var(--sop-surface-3);
	border-color: transparent;
}
.global-search-box.z-bandbox > input.z-bandbox-input:focus {
	background-color: var(--sop-surface);
	border-color: var(--sop-accent);
	box-shadow: var(--sop-focus-ring);
}
.global-search-box.z-bandbox > .z-bandbox-button {
	background-color: var(--sop-surface-3);
	border-color: transparent;
}

<%-- desktop window tabs: underline style --%>
.desktop-tabbox > .z-tabs {
	background-color: var(--sop-surface);
	border-bottom: 1px solid var(--sop-border);
}
.desktop-tabbox > .z-tabs .z-tab {
	background: transparent;
	border: none;
	border-bottom: 2px solid transparent;
	border-radius: 0;
	color: var(--sop-text-muted);
}
.desktop-tabbox > .z-tabs .z-tab:hover {
	background: var(--sop-surface-2);
	color: var(--sop-text);
}
.desktop-tabbox > .z-tabs .z-tab.z-tab-selected {
	background: transparent;
	border-bottom-color: var(--sop-accent);
	color: var(--sop-text);
}
.desktop-tabbox > .z-tabs .z-tab.z-tab-selected .z-tab-text {
	color: var(--sop-text);
	font-weight: 600;
}

<%-- side columns (menu, favourites) --%>
.desktop-left-column, .desktop-right-column {
	padding-top: 6px;
}

<%-- dashboard: gadgets as cards --%>
.desktop-home-tabpanel {
	background-color: var(--sop-bg);
}
.dashboard-widget.z-panel {
	background-color: var(--sop-surface);
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	box-shadow: var(--sop-shadow-sm);
	overflow: hidden;
}
.dashboard-widget.z-panel > .z-panel-head {
	background: transparent;
	border-bottom: 1px solid var(--sop-border);
	padding: 8px 12px;
}
.dashboard-widget .z-panel-head .z-panel-header,
.dashboard-widget .z-caption .z-caption-content {
	color: var(--sop-text);
	font-weight: 600;
}
.dashboard-widget > .z-panel-body,
.dashboard-widget > .z-panel-body > .z-panelchildren {
	background-color: var(--sop-surface);
}

<%-- panels in side columns --%>
.desktop-left-column .z-panel,
.desktop-right-column .z-panel {
	border-radius: var(--sop-radius-lg);
}

<%-- AD window toolbar: flat icon buttons --%>
.adwindow-north, .adwindow-toolbar, .adwindow-toolbar.z-toolbar {
	background-color: var(--sop-surface);
}
.adwindow-toolbar.z-toolbar {
	border-bottom: 1px solid var(--sop-border);
}
.toolbar-button {
	border-radius: var(--sop-radius);
	transition: background-color .12s ease, color .12s ease;
}
.toolbar-button .z-toolbarbutton-content {
	border-radius: var(--sop-radius);
}
.font-icon-toolbar-button.toolbar-button:hover {
	color: var(--sop-accent-text);
	background-color: var(--sop-accent-soft);
}
.z-toolbarbutton:focus-visible {
	outline: none;
	box-shadow: var(--sop-focus-ring);
}
.z-toolbarbutton:focus:not(:focus-visible) {
	color: inherit;
	background-color: transparent;
}
.toolbar-button.z-toolbarbutton-checked,
.font-icon-toolbar-button.toolbar-button.z-toolbarbutton-checked {
	color: var(--sop-accent-text) !important;
	background-color: var(--sop-accent-soft) !important;
}

<%-- breadcrumb + status line --%>
.adwindow-breadcrumb {
	border-bottom: 1px solid var(--sop-border);
}
.adwindow-breadcrumb-paths .z-a,
.adwindow-breadcrumb-paths a {
	color: var(--sop-text-muted);
}
.adwindow-status {
	border-top: 1px solid var(--sop-border);
	color: var(--sop-text-muted);
}

<%-- form area --%>
.adtab-form, .adwindow-form.z-grid > .z-grid-body {
	background-color: var(--sop-surface);
}
.field-label.z-label, .form-label {
	color: var(--sop-text-muted);
}
.mandatory-decorator-text {
	color: var(--sop-danger);
	font-size: 11px;
}
<%-- idempiere-mandatory is only set while a mandatory field is empty: a 2px bar marks it
     without the reddish border (the label still turns red) --%>
.idempiere-mandatory, .idempiere-mandatory input, .idempiere-mandatory a {
	border-color: var(--sop-border-strong);
}
input.idempiere-mandatory, .idempiere-mandatory > input:first-child,
textarea.idempiere-mandatory {
	box-shadow: inset 2px 0 0 var(--sop-danger);
}
.idempiere-zoomable-label {
	text-decoration: underline dotted;
	text-underline-offset: 3px;
}
.idempiere-zoomable-label:hover {
	color: var(--sop-accent-text);
}

<%-- field groups: section titles instead of lines --%>
tr.z-group {
	background: transparent;
}
.z-group td.z-group-inner {
	border-bottom: 1px solid var(--sop-border) !important;
	padding: 10px 2px 4px;
}
.z-group-header .z-label {
	color: var(--sop-text);
	font-size: 12px;
	font-weight: 600;
	letter-spacing: .02em;
	text-transform: uppercase;
}
.z-group-icon {
	color: var(--sop-text-subtle);
}

<%-- inputs --%>
.z-textbox, .z-decimalbox, .z-intbox, .z-longbox, .z-doublebox,
.z-datebox-input, .z-timebox-input, .z-combobox-input, .z-bandbox-input,
.z-spinner-input, .z-doublespinner-input {
	border-radius: var(--sop-radius);
	transition: border-color .12s ease, box-shadow .12s ease;
}
.z-textbox:focus, .z-decimalbox:focus, .z-intbox:focus, .z-longbox:focus,
.z-doublebox:focus, .z-datebox-input:focus, .z-timebox-input:focus,
.z-combobox-input:focus, .z-bandbox-input:focus,
.z-spinner-input:focus, .z-doublespinner-input:focus {
	border-color: var(--sop-accent);
	box-shadow: var(--sop-focus-ring);
	background: var(--sop-surface);
	outline: none;
}
.z-textbox[readonly]:focus, .z-decimalbox[readonly]:focus, .z-intbox[readonly]:focus,
.z-datebox-input[readonly]:focus, .z-combobox-input[readonly]:focus {
	background: var(--zk-input-element-readonly-background-color);
}
.z-combobox-input, .z-bandbox-input {
	border-radius: var(--sop-radius) 0 0 var(--sop-radius);
}
.z-combobox-button, .z-bandbox-button {
	border-radius: 0 var(--sop-radius) var(--sop-radius) 0;
	color: var(--sop-text-muted);
}
.editor-button, .z-button.editor-button, .z-button-os.editor-button {
	border-radius: var(--sop-radius);
}
.z-chosenbox {
	border-radius: var(--sop-radius);
	border-color: var(--sop-border-strong);
}
input[type="checkbox"] {
	accent-color: var(--sop-accent);
}
input[type="checkbox"]:checked {
	background-color: var(--sop-accent);
}

<%-- buttons --%>
.z-button {
	border-radius: var(--sop-radius);
	font-weight: 500;
	transition: background-color .12s ease, border-color .12s ease;
}
.z-button:not(.editor-button) {
	box-shadow: var(--sop-shadow-sm);
}
.z-button:focus-visible {
	box-shadow: var(--sop-focus-ring);
}
.z-button-os {
	border: 1px solid var(--sop-border-strong);
	background-color: var(--sop-surface);
	color: var(--sop-text);
}
.z-button-os [class^="z-icon-"], .z-button-os:hover [class^="z-icon-"] {
	color: var(--sop-text-muted);
}
.btn-cancel, .btn-help {
	border: 1px solid var(--sop-border-strong);
}

<%-- grid / listbox --%>
.z-grid, .z-listbox, .z-tree {
	border-color: var(--sop-border);
}
.z-grid .z-column, .z-listheader, .z-treecol {
	border-left-color: var(--sop-border);
	border-bottom: 1px solid var(--sop-border);
}
.z-column-content, .z-listheader-content, .z-treecol-content {
	color: var(--sop-text-muted);
	font-weight: 600;
}
.adtab-grid .z-row .z-cell, .z-listitem .z-listcell {
	border-bottom: 1px solid var(--sop-border);
}
<%-- keep AD grid rows compact: ZK uses the 24px button height as cell line-height --%>
.adtab-grid .z-grid-body .z-cell {
	line-height: 20px;
}
.adtab-grid .z-grid-body .z-cell .z-button {
	padding: 0 10px;
	line-height: 18px;
	box-shadow: none;
}
.z-listitem.z-listitem-selected > .z-listcell {
	background-color: var(--sop-accent-selected);
}
.z-grid tbody tr.highlight td.z-cell {
	box-shadow: inset 0 1px 0 var(--sop-accent-selected);
}
<%-- frozen-column scroll bar ships a light gradient PNG --%>
.z-frozen {
	background: var(--sop-surface-2);
}
.z-paging, .adtab-grid-south .z-paging {
	border-top: 1px solid var(--sop-border);
}
.z-paging-button, .z-paging-input {
	border-radius: var(--sop-radius-sm);
}

<%-- detail pane --%>
.adwindow-detailpane-tabbox > .z-tabs {
	border-bottom: 1px solid var(--sop-border);
}
.adwindow-detailpane-tabbox .z-tab {
	border: none;
	border-bottom: 2px solid transparent;
	background: transparent;
}
.adwindow-detailpane-tabbox .z-tab-selected {
	border-bottom-color: var(--sop-accent);
	background: transparent;
}
.adwindow-detailpane-tabbox .z-tab-selected span.z-tab-text {
	color: var(--sop-text);
	font-weight: 600;
}
.adwindow-detailpane-toolbar {
	background-color: var(--sop-surface-2);
	border-bottom: 1px solid var(--sop-border);
}

<%-- dialogs and popups --%>
.z-window-modal, .z-window-overlapped, .z-window-popup, .z-window-highlighted {
	border-radius: var(--sop-radius-lg);
	border: 1px solid var(--sop-border);
	box-shadow: var(--sop-shadow-lg);
}
.z-window-modal .z-window-header,
.z-window-overlapped .z-window-header,
.z-window-popup .z-window-header,
.z-window-highlighted .z-window-header {
	font-weight: 600;
}
.z-popup, .z-menupopup, .z-combobox-popup, .z-bandbox-popup, .z-datebox-popup {
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius);
	box-shadow: var(--sop-shadow-md);
}
.z-menupopup .z-menuitem-content, .z-menupopup .z-menu-content {
	border-radius: var(--sop-radius-sm);
}
.z-modal-mask {
	background-color: var(--sop-mask);
	opacity: 1;
}
.z-notification-content {
	border-radius: var(--sop-radius);
	box-shadow: var(--sop-shadow-md);
}

<%-- menu tree --%>
.menu-panel .z-treerow .z-treecell-content {
	border-radius: var(--sop-radius-sm);
}
.z-treerow:hover > .z-treecell {
	background-color: var(--sop-accent-soft);
}
.z-treerow.z-treerow-selected > .z-treecell {
	background-color: var(--sop-accent-selected);
}

<%-- ===================================================================== --%>
<%-- login card (LoginPanel builds a table; restacked here as a single column) --%>
<%-- ===================================================================== --%>
.login-window .z-window-content {
	background: transparent;
}
.login-window {
	background:
		radial-gradient(1200px 600px at 10% -10%, color-mix(in srgb, var(--sop-accent) 12%, transparent), transparent 60%),
		var(--sop-bg);
}
.login-box.z-window {
	width: min(400px, 92vw);
	background: var(--sop-surface);
	border: 1px solid var(--sop-border);
	border-radius: 14px;
	box-shadow: 0 1px 3px rgba(16, 24, 40, 0.06), 0 24px 48px -24px rgba(16, 24, 40, 0.22);
	padding: 32px 32px 24px;
	box-sizing: border-box;
}
.login-box.z-window > .z-window-content {
	padding: 0;
	background: transparent;
}
.login-box-header, .login-box-body, .login-box-footer {
	width: auto !important;
	height: auto !important;
	background: transparent !important;
	border: none !important;
	border-radius: 0 !important;
	box-shadow: none !important;
	margin: 0 !important;
	padding: 0 !important;
}
.login-box:not(:has(.z-icon-Cancel)) .login-box-header {
	display: none;
}
.login-box-header-txt {
	display: block !important;
	padding: 0 0 4px !important;
	font-size: 22px !important;
	font-weight: 700;
	letter-spacing: -0.02em;
	color: var(--sop-text) !important;
}
table.login-box-body, table.login-box-body > tbody,
table.login-box-body > tbody > tr, table.login-box-body > tbody > tr > td {
	display: block;
	width: 100% !important;
	box-sizing: border-box;
}
td.login-box-header-logo {
	text-align: left;
	padding: 8px 0 4px !important;
}
td.login-box-header-logo img {
	height: 44px !important;
	width: auto !important;
}
td.login-label {
	text-align: left;
	padding: 16px 0 6px !important;
	color: var(--sop-text);
}
td.login-label .z-label {
	font-size: 13px;
	font-weight: 600;
}
td.login-label:has(> .z-label:empty) {
	display: none;
}
td.login-field {
	padding: 0 !important;
	text-align: left;
}
.login-field input:not([type="checkbox"]),
.login-field .z-combobox-input {
	width: 100% !important;
	height: 40px;
	padding: 0 12px;
	box-sizing: border-box;
	font-size: 14px;
	border-radius: 8px;
	background-color: var(--sop-surface);
}
.login-box:not(:has(.z-icon-Cancel)) .login-field input:not([type="checkbox"]) {
	padding-left: 38px;
}
<%-- field icons as pseudo-elements: Chrome autofill would paint over a background-image --%>
td.login-field {
	position: relative;
}
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(input[autocomplete="username"]) > td.login-field::before,
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(input[type="password"]) > td.login-field::before,
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(.z-combobox) > td.login-field::before {
	content: "";
	position: absolute;
	left: 12px;
	top: 20px;
	width: 17px;
	height: 17px;
	transform: translateY(-50%);
	background-repeat: no-repeat;
	background-position: center;
	background-size: 17px 17px;
	pointer-events: none;
	z-index: 1;
}
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(input[autocomplete="username"]) > td.login-field::before {
	background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238b94a3' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'%3E%3Ccircle cx='12' cy='8' r='4'/%3E%3Cpath d='M4 20c1.5-3.5 4.5-5 8-5s6.5 1.5 8 5'/%3E%3C/svg%3E");
}
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(input[type="password"]) > td.login-field::before {
	background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238b94a3' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'%3E%3Crect x='5' y='11' width='14' height='9' rx='2'/%3E%3Cpath d='M8 11V8a4 4 0 0 1 8 0v3'/%3E%3C/svg%3E");
}
.login-box:not(:has(.z-icon-Cancel)) table.login-box-body tr:has(.z-combobox) > td.login-field::before {
	background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%238b94a3' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'%3E%3Ccircle cx='12' cy='12' r='9'/%3E%3Cpath d='M3 12h18M12 3c2.5 2.7 3.8 5.7 3.8 9s-1.3 6.3-3.8 9c-2.5-2.7-3.8-5.7-3.8-9s1.3-6.3 3.8-9z'/%3E%3C/svg%3E");
}
.login-field .z-combobox, .login-field .z-datebox {
	display: flex;
	width: 100% !important;
	<%-- ZK pins comboboxes to --zk-combo-input-height (24px); the 40px input would overflow the next label --%>
	height: 40px;
}
.login-field .z-combobox-input {
	flex: 1;
	border-radius: 8px 0 0 8px;
}
.login-field .z-combobox-button {
	height: 40px;
	width: 36px;
	border-radius: 0 8px 8px 0;
	display: inline-flex;
	align-items: center;
	justify-content: center;
}
<%-- "select role" / "remember me" rows grouped in one soft box. Only visible checkboxes count, so a hidden one
     (e.g. "Preferred" in the MFA panel) neither leaves an empty box nor breaks the first/last row. ZK writes
     "display:none" when rendering and "display: none" when hiding later, so both are excluded. --%>
table.login-box-body > tbody > tr:has(.z-checkbox):not(:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"]))) {
	display: none !important;
}
table.login-box-body > tbody > tr:has(.z-checkbox) {
	background: var(--sop-surface-2);
	border: 1px solid var(--sop-border);
	border-top: none;
	padding: 4px 12px;
}
table.login-box-body > tbody > tr:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"])):not(tr:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"])) + tr) {
	margin-top: 18px;
	border-top: 1px solid var(--sop-border);
	border-radius: 8px 8px 0 0;
	padding-top: 10px;
}
table.login-box-body > tbody > tr:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"])):not(:has(+ tr .z-checkbox:not([style*="display:none"]):not([style*="display: none"]))) {
	border-radius: 0 0 8px 8px;
	padding-bottom: 10px;
}
table.login-box-body > tbody > tr:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"])):not(tr:has(.z-checkbox:not([style*="display:none"]):not([style*="display: none"])) + tr):not(:has(+ tr .z-checkbox:not([style*="display:none"]):not([style*="display: none"]))) {
	border-radius: 8px;
}
.login-field .z-checkbox-content {
	font-size: 13px;
	color: var(--sop-text);
}
<%-- role panel: RolePanel right-aligns its labels inline and underlines "Defaults" --%>
td.login-label > .z-div {
	text-align: left !important;
}
td.login-label > .z-div[style*="underline"] {
	text-decoration: none !important;
	margin-top: 10px;
	padding-top: 14px;
	border-top: 1px solid var(--sop-border);
}
td.login-label > .z-div[style*="underline"] .z-label {
	color: var(--sop-text-subtle);
	font-size: 11px;
	font-weight: 600;
	letter-spacing: .06em;
	text-transform: uppercase;
}
.login-box:has(.z-icon-Cancel) table.login-box-body tr > td.login-field::before {
	content: none;
}
.login-box:has(.z-icon-Cancel) table.login-box-body tr > td.login-field input:not([type="checkbox"]) {
	padding-left: 12px;
}
.login-field .z-datebox-input {
	flex: 1 1 auto;
	width: auto !important;
	border-radius: 8px 0 0 8px;
}
.login-field .z-datebox-button {
	flex: 0 0 36px;
	height: 40px;
	width: 36px;
	border: 1px solid var(--sop-border-strong) !important;
	border-left: none !important;
	border-radius: 0 8px 8px 0;
}
<%-- reset/change password and MFA panels replace the sclass, so their buttons only keep login-btn: match by icon --%>
.login-btn.btn-cancel, .login-box-footer .login-btn:has(> .z-icon-Cancel) {
	width: 100%;
	height: 40px;
	border-radius: 8px;
	background: var(--sop-surface) !important;
	border: 1px solid var(--sop-border-strong) !important;
	color: var(--sop-text) !important;
	box-shadow: none !important;
}
.login-btn.btn-cancel:hover, .login-box-footer .login-btn:has(> .z-icon-Cancel):hover {
	background: var(--sop-surface-3) !important;
}
<%-- reset/change password panels: drop rows whose fields are all hidden (ZK shows them again when needed) --%>
.login-box:has(.z-icon-Cancel) table.login-box-body > tbody > tr:has(> td.login-field):not(:has(> td.login-field > :not([style*="display:none"]):not([style*="display: none"]))) {
	display: none;
}
<%-- those panels' OK/Cancel are icon only (translated text in title); the login and role panels keep btn-ok/btn-cancel and set their own label --%>
.login-box-footer .login-btn:not(.btn-ok):has(> .z-icon-Ok)[title]::after {
	content: attr(title);
	margin-left: 6px;
}
.login-box-footer .login-btn:not(.btn-cancel):has(> .z-icon-Cancel)[title]::after {
	content: attr(title);
	margin-left: 6px;
}
<%-- footer: full-width primary button, Help as a quiet link --%>
.login-box-footer {
	padding-top: 22px !important;
}
.login-box-footer .confirm-panel, .login-box-footer-pnl {
	display: flex;
	flex-direction: column;
	width: 100% !important;
	height: auto !important;
	margin: 0 !important;
	padding: 0 !important;
}
.login-box-footer .confirm-panel-left, .login-box-footer .confirm-panel-center {
	display: none;
}
.login-box-footer .confirm-panel-right {
	display: flex !important;
	flex-direction: column;
	gap: 6px;
	width: 100%;
}
.login-box-footer .confirm-panel-right > .z-hlayout-inner {
	width: 100%;
	padding: 0 !important;
}
.login-btn.btn-ok, .login-box-footer .login-btn:has(> .z-icon-Ok) {
	width: 100%;
	height: 42px;
	font-size: 15px !important;
	font-weight: 600;
	border-radius: 8px;
}
.login-btn.btn-help, .login-btn.btn-help:hover {
	width: 100%;
	background: transparent !important;
	border: none !important;
	box-shadow: none !important;
	color: var(--sop-text-muted) !important;
	font-size: 13px !important;
}
.login-btn.btn-help:hover {
	color: var(--sop-accent-text) !important;
}
.login-btn.btn-help .z-icon-Help {
	color: inherit !important;
}
<%-- SSO button (LoginPanel.createSSOLoginButton, sclass "sso-login-btn"). Core puts its row inside the body
     table, above the footer. The form becomes a flex column and the table "disappears" (display: contents),
     so the SSO row can be ordered after the footer: fields, OK, divider, SSO button. --%>
.login-box form:has(> table.login-box-body) {
	display: flex;
	flex-direction: column;
}
.login-box form:has(> table.login-box-body) > table.login-box-body,
.login-box form:has(> table.login-box-body) > table.login-box-body > tbody {
	display: contents;
}
.login-box form:has(> table.login-box-body) > .login-box-footer {
	order: 2;
}
.login-box table.login-box-body > tbody > tr:has(.sso-login-btn) {
	order: 3;
}
<%-- divider line above the SSO buttons, only when the local login form (OK button) is shown --%>
.login-box form:has(> table.login-box-body):has(.login-btn.btn-ok) tr:has(.sso-login-btn)::before {
	content: "";
	display: block;
	height: 1px;
	margin: 18px 0;
	background: var(--sop-border);
}
<%-- core adds one row per SSO provider: one divider only, and a gap between the buttons --%>
.login-box form:has(> table.login-box-body):has(.login-btn.btn-ok) tr:has(.sso-login-btn) + tr:has(.sso-login-btn)::before {
	content: none;
}
.login-box table.login-box-body > tbody > tr:has(.sso-login-btn) + tr:has(.sso-login-btn) {
	margin-top: 8px;
}
.login-box td:has(> .sso-login-btn) {
	display: block !important;
	width: 100% !important;
	padding: 0 !important;
}
.login-box .sso-login-btn.z-button {
	display: flex !important;
	align-items: center;
	justify-content: center;
	gap: 8px;
	width: 100% !important;
	max-width: none !important;
	height: 42px;
	box-sizing: border-box;
	font-size: 14px !important;
	font-weight: 600;
	border-radius: 8px !important; <%-- core login.css sets 20px !important and width 65% !important --%>
	padding: 0 16px !important;
	overflow: visible;
	background: var(--sop-surface) !important;
	border: 1px solid var(--sop-accent) !important;
	color: var(--sop-accent-text) !important;
	box-shadow: none !important;
	cursor: pointer;
}
.login-box .sso-login-btn:hover {
	background: var(--sop-accent-soft) !important;
}
.login-box .sso-login-btn:focus-visible {
	box-shadow: var(--sop-focus-ring) !important;
}
.login-box .sso-login-btn img {
	position: static;
	height: 18px;
	width: auto;
}
<%-- keep "Forgot my password" off the buttons --%>
.login-box td.login-field:has(> a) {
	padding: 18px 0 16px !important;
}
<%-- classic layout: version-info.zul ships its own <style>, so this needs the extra parent selector --%>
.login-west-panel {
	border-right: 1px solid var(--sop-border);
}
.login-west-panel .versionInfoBox {
	background-color: var(--sop-surface-2);
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	color: var(--sop-text-muted);
	margin: 12px;
	padding: 8px 6px;
}

<%-- ===================================================================== --%>
<%-- split-screen login (zul/login/modern-login.zul)                         --%>
<%-- ===================================================================== --%>
.modern-login.login-window {
	background: var(--sop-bg);
}
.modern-login td.login-box-header-logo {
	display: none;
}
.modern-login > .z-west-splitter, .modern-login .z-west-splitter {
	display: none !important;
}
<%-- --mlh-color comes from SysConfig SOP_LOGIN_HERO_COLOR (modern-login-hero.zul) --%>
.modern-login {
	--mlh-color: #1e40af;
}
<%-- the login card follows the panel color. ZK variables are resolved on :root, so the ones that
     derive from --sop-accent have to be declared again here to pick up the new value --%>
.modern-login.login-window {
	--sop-accent: var(--mlh-color);
	--sop-accent-hover: color-mix(in srgb, var(--mlh-color) 85%, #000);
	--sop-accent-active: color-mix(in srgb, var(--mlh-color) 72%, #000);
	--sop-accent-text: color-mix(in srgb, var(--mlh-color) 80%, #000);
	--sop-accent-soft: color-mix(in srgb, var(--mlh-color) 8%, #fff);
	--sop-accent-selected: color-mix(in srgb, var(--mlh-color) 16%, #fff);
	--sop-focus-ring: 0 0 0 3px color-mix(in srgb, var(--mlh-color) 22%, transparent);
	--zk-color-primary: var(--sop-accent);
	--zk-color-primary-dark: var(--sop-accent-active);
	--zk-color-primary-light: var(--sop-accent-hover);
	--zk-color-primary-lighter: var(--sop-accent-soft);
	--zk-color-accent: var(--sop-accent);
	--zk-focus-border-color: var(--sop-accent);
	--zk-checked-color: var(--sop-accent);
	--zk-hover-background-color: var(--sop-accent-soft);
	--zk-selected-background-color: var(--sop-accent-selected);
	--zk-selected-hover-background-color: var(--sop-accent-selected);
	--zk-input-focus-border-color: var(--sop-accent);
	--zk-button-background-color: var(--sop-accent);
	--zk-button-hover-background-color: var(--sop-accent-hover);
	--zk-button-active-background-color: var(--sop-accent-active);
	--zk-button-focus-background-color: var(--sop-accent);
	--zk-button-focus-border-color: var(--sop-accent-active);
	--zk-input-element-hover-background-color: var(--sop-accent-soft);
	--zk-input-element-hover-icon-color: var(--sop-accent-text);
	--zk-input-element-checkbox-focus-border-color: var(--sop-accent);
	--zk-input-element-checkbox-focus-color: var(--sop-accent);
	--zk-field-editor-chosenbox-focus-border-color: var(--sop-accent);
}
.modern-login .login-west-panel {
	border: none;
	background:
		radial-gradient(520px 420px at 0% 0%, rgba(34, 211, 238, 0.16), transparent 70%),
		radial-gradient(560px 460px at 100% 100%, rgba(255, 255, 255, 0.10), transparent 70%),
		linear-gradient(135deg,
			color-mix(in srgb, var(--mlh-color) 80%, #000) 0%,
			var(--mlh-color) 48%,
			color-mix(in srgb, var(--mlh-color) 50%, #000) 100%);
	color: #ffffff;
}
.modern-login .login-west-panel > .z-west-body {
	padding: 0;
	background:
		linear-gradient(to right, rgba(255, 255, 255, 0.045) 1px, transparent 1px) 0 0 / 36px 36px,
		linear-gradient(to bottom, rgba(255, 255, 255, 0.045) 1px, transparent 1px) 0 0 / 36px 36px;
}
.mlh {
	min-height: 100%;
	box-sizing: border-box;
	padding: 48px clamp(28px, 4.5vw, 64px) 28px;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	color: #ffffff;
}
.mlh-brand {
	display: flex;
	align-items: center;
	gap: 14px;
}
.mlh-logo-link {
	display: inline-flex;
	flex-shrink: 0;
}
<%-- stock login-logo.png is the swirl with the wordmark below it: show only the swirl, in a glass tile --%>
.mlh-logo-stock {
	align-items: flex-start;
	justify-content: center;
	width: 56px;
	height: 56px;
	box-sizing: border-box;
	overflow: hidden;
	border-radius: 14px;
	background: rgba(255, 255, 255, 0.10);
	border: 1px solid rgba(255, 255, 255, 0.22);
}
.mlh .mlh-logo-stock .mlh-logo {
	height: 70px;
	max-width: none;
	margin-top: 5px;
}
<%-- a company logo (ZK_LOGO_LARGE) is shown whole --%>
.mlh .mlh-logo-custom .mlh-logo {
	max-height: 56px;
	max-width: 220px;
	width: auto;
}
<%-- in its own colors the logo sits on a white tile, so opaque (non-transparent) logos look right too --%>
.mlh .mlh-logo-custom:not(.mlh-logo-white) {
	padding: 6px;
	border-radius: 12px;
	background: #ffffff;
	box-shadow: 0 4px 12px rgba(0, 0, 0, 0.18);
}
.mlh .mlh-logo-custom:not(.mlh-logo-white) .mlh-logo {
	max-height: 44px;
}
.mlh .mlh-logo-white .mlh-logo {
	filter: brightness(0) invert(1);
}
.mlh-brand-text {
	display: flex;
	flex-direction: column;
}
.mlh .mlh-name.z-label {
	color: #ffffff;
	font-size: 22px;
	font-weight: 700;
	letter-spacing: -0.01em;
}
.mlh .mlh-subtitle.z-label {
	color: rgba(255, 255, 255, 0.72);
	font-size: 12px;
}
.mlh-copy {
	display: flex;
	flex-direction: column;
	align-items: flex-start;
	margin-top: clamp(32px, 7vh, 72px);
	max-width: 580px;
}
.mlh-chip {
	display: inline-flex;
	align-items: center;
	gap: 8px;
	margin-bottom: 18px;
	padding: 4px 12px;
	border-radius: 999px;
	background: rgba(255, 255, 255, 0.10);
	border: 1px solid rgba(255, 255, 255, 0.18);
}
.mlh .mlh-chip .z-label {
	color: #bfdbfe;
	font-size: 12px;
	font-weight: 500;
}
.mlh-dot {
	width: 8px;
	height: 8px;
	border-radius: 50%;
	background: #22d3ee;
}
.mlh .mlh-title.z-label {
	display: block;
	margin: 0 0 14px;
	color: #ffffff;
	font-size: clamp(28px, 2.7vw, 42px);
	line-height: 1.12;
	font-weight: 800;
	letter-spacing: -0.025em;
}
.mlh .mlh-lead.z-label {
	display: block;
	color: rgba(255, 255, 255, 0.80);
	font-size: 16px;
	line-height: 1.6;
}
.mlh-cards {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
	gap: 12px;
	width: 100%;
	margin-top: 36px;
}
.mlh-card {
	display: flex;
	flex-direction: column;
	gap: 4px;
	padding: 16px;
	border-radius: 12px;
	background: rgba(255, 255, 255, 0.06);
	border: 1px solid rgba(255, 255, 255, 0.12);
}
.mlh .mlh-card-icon {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	width: 32px;
	height: 32px;
	margin-bottom: 8px;
	border-radius: 8px;
	background: rgba(255, 255, 255, 0.10);
	color: #67e8f9;
	font-size: 15px;
}
.mlh .mlh-card-title.z-label {
	color: #ffffff;
	font-size: 13px;
	font-weight: 600;
}
.mlh .mlh-card-text.z-label {
	color: rgba(255, 255, 255, 0.68);
	font-size: 12.5px;
	line-height: 1.45;
}
<%-- demo credentials box (login-info.zul, only when SysConfig shows it) --%>
.mlh .loginInfoBox {
	max-width: 580px;
	margin: 28px 0 0 !important;
	padding: 12px !important;
	background: rgba(255, 255, 255, 0.08) !important;
	border: 1px solid rgba(255, 255, 255, 0.15);
	border-radius: 12px !important;
	color: rgba(255, 255, 255, 0.85);
}
.mlh .loginInfoBox a {
	color: #93c5fd;
}
.mlh-footer {
	display: flex;
	justify-content: space-between;
	gap: 16px;
	margin-top: 32px;
	padding-top: 16px;
	border-top: 1px solid rgba(255, 255, 255, 0.12);
}
.mlh .mlh-footer .z-label {
	color: rgba(255, 255, 255, 0.65);
	font-size: 12px;
}
.mlh .mlh-footer .z-a {
	color: #ffffff;
	font-size: 12px;
	text-decoration: none;
}
.mlh .mlh-footer .z-a:hover {
	text-decoration: underline;
}
<%-- narrow screens: drop the brand panel, keep the card (ZK positions center inline) --%>
@media screen and (max-width: 1023px) {
	.modern-login .z-west, .modern-login .z-west-collapsed {
		display: none !important;
	}
	.modern-login .z-center,
	.modern-login .z-center > .z-center-body,
	.modern-login .z-center > .z-center-body > .z-vlayout {
		left: 0 !important;
		width: 100% !important;
	}
	.modern-login td.login-box-header-logo {
		display: block;
	}
}

<%-- Chrome autofill paints inputs light blue --%>
input:-webkit-autofill, input:-webkit-autofill:hover {
	-webkit-text-fill-color: var(--sop-text);
	box-shadow: 0 0 0 1000px var(--sop-surface) inset;
}
input:-webkit-autofill:focus {
	-webkit-text-fill-color: var(--sop-text);
	box-shadow: 0 0 0 1000px var(--sop-surface) inset, var(--sop-focus-ring);
}

<%-- ===================================================================== --%>
<%-- dashboard gadgets shipped with the theme (zul/sop/*.zul)              --%>
<%-- ===================================================================== --%>
.sop-link {
	cursor: pointer;
}
.sop-empty.z-label {
	display: block;
	padding: 12px 4px;
	color: var(--sop-text-subtle);
}
.sop-num {
	text-align: right;
	font-variant-numeric: tabular-nums;
}

<%-- indicators: four stat cards --%>
.sop-kpi {
	display: grid;
	grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
	gap: 12px;
	padding: 4px 2px;
}
.sop-kpi-card {
	display: flex;
	flex-direction: column;
	gap: 6px;
	padding: 14px 16px;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	background: var(--sop-surface);
	transition: border-color .12s ease, box-shadow .12s ease;
}
.sop-kpi-link:hover {
	border-color: var(--sop-border-strong);
	box-shadow: var(--sop-shadow-md);
}
.sop-kpi-head {
	display: flex;
	align-items: flex-start;
	justify-content: space-between;
	gap: 8px;
}
.sop-kpi .sop-kpi-label.z-label {
	color: var(--sop-text-muted);
	font-size: 11px;
	font-weight: 600;
	letter-spacing: .05em;
	text-transform: uppercase;
}
.sop-kpi-icon {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	flex-shrink: 0;
	width: 32px;
	height: 32px;
	border-radius: 8px;
	font-size: 15px;
	color: var(--sop-accent-text);
	background: var(--sop-accent-soft);
}
.sop-kpi-icon-invoiced { color: var(--sop-success); background: var(--sop-success-soft); }
.sop-kpi-icon-deliver { color: var(--sop-warning); background: var(--sop-warning-soft); }
.sop-kpi-icon-workflow { color: var(--sop-danger); background: var(--sop-danger-soft); }
.sop-kpi .sop-kpi-value.z-label {
	color: var(--sop-text);
	font-size: 26px;
	font-weight: 700;
	line-height: 1.15;
	letter-spacing: -0.02em;
	font-variant-numeric: tabular-nums;
	white-space: nowrap;
	overflow: hidden;
	text-overflow: ellipsis;
}
.sop-kpi-foot {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 6px;
	min-height: 20px;
}
.sop-kpi .sop-kpi-trend.z-label {
	padding: 1px 6px;
	border-radius: 4px;
	font-size: 11.5px;
	font-weight: 600;
}
.sop-kpi .sop-kpi-trend-up.z-label { color: var(--sop-success); background: var(--sop-success-soft); }
.sop-kpi .sop-kpi-trend-down.z-label { color: var(--sop-danger); background: var(--sop-danger-soft); }
.sop-kpi .sop-kpi-trend-flat.z-label { color: var(--sop-text-muted); background: var(--sop-surface-3); }
.sop-kpi .sop-kpi-note.z-label {
	color: var(--sop-text-subtle);
	font-size: 12px;
}

<%-- pending documents --%>
.sop-pending-table {
	display: flex;
	flex-direction: column;
}
.sop-pending-row {
	display: grid;
	grid-template-columns: minmax(120px, 1.3fr) minmax(100px, 1.4fr) minmax(90px, 1fr) minmax(90px, auto);
	align-items: center;
	gap: 12px;
	padding: 8px 6px;
	border-bottom: 1px solid var(--sop-border);
}
.sop-pending-row.sop-link:hover {
	background: var(--sop-accent-soft);
}
.sop-pending-row:last-child {
	border-bottom: none;
}
.sop-pending-header {
	padding-top: 2px;
	padding-bottom: 6px;
}
.sop-pending .sop-pending-header .z-label {
	color: var(--sop-text-subtle);
	font-size: 11px;
	font-weight: 600;
	letter-spacing: .05em;
	text-transform: uppercase;
}
.sop-pending-doc {
	display: flex;
	flex-direction: column;
	min-width: 0;
}
.sop-pending .sop-pending-no.z-label {
	color: var(--sop-accent-text);
	font-weight: 600;
}
.sop-pending .sop-pending-sub.z-label, .sop-pending .sop-pending-partner.z-label {
	color: var(--sop-text-muted);
	font-size: 12px;
	overflow: hidden;
	text-overflow: ellipsis;
	white-space: nowrap;
}
.sop-pending .sop-pending-partner.z-label {
	color: var(--sop-text);
	font-size: 13px;
}
.sop-chip.z-label {
	display: inline-block;
	padding: 2px 8px;
	border-radius: 999px;
	font-size: 11.5px;
	font-weight: 600;
	white-space: nowrap;
	color: var(--sop-text-muted);
	background: var(--sop-surface-3);
	border: 1px solid var(--sop-border);
}
.sop-chip-ip.z-label { color: var(--sop-accent-text); background: var(--sop-accent-soft); border-color: transparent; }
.sop-chip-in.z-label { color: var(--sop-danger); background: var(--sop-danger-soft); border-color: transparent; }
.sop-chip-wp.z-label, .sop-chip-wc.z-label { color: var(--sop-warning); background: var(--sop-warning-soft); border-color: transparent; }
.sop-chip-ap.z-label { color: var(--sop-success); background: var(--sop-success-soft); border-color: transparent; }

<%-- performance bars --%>
.sop-perf {
	display: flex;
	flex-direction: column;
	gap: 10px;
	padding: 4px 2px;
}
.sop-perf-item {
	padding: 10px 12px;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	transition: border-color .12s ease, background-color .12s ease;
}
.sop-perf-item:hover {
	border-color: var(--sop-border-strong);
	background: var(--sop-surface-2);
}
.sop-perf-head, .sop-perf-foot {
	display: flex;
	justify-content: space-between;
	gap: 8px;
}
.sop-perf .sop-perf-name.z-label {
	color: var(--sop-text);
	font-weight: 600;
}
.sop-perf .sop-perf-pct.z-label {
	color: var(--sop-accent-text);
	font-weight: 700;
	font-variant-numeric: tabular-nums;
}
.sop-perf-track {
	height: 6px;
	margin: 8px 0 6px;
	border-radius: 999px;
	background: var(--sop-surface-3);
	overflow: hidden;
}
.sop-perf-bar {
	height: 100%;
	border-radius: 999px;
	background-color: var(--sop-accent);
}
.sop-perf .sop-perf-foot .z-label {
	color: var(--sop-text-subtle);
	font-size: 12px;
	font-variant-numeric: tabular-nums;
}

<%-- ===================================================================== --%>
<%-- dashboard: standard gadgets                                            --%>
<%-- ===================================================================== --%>
<%-- calendar (ZK calendar add-on ships white backgrounds and orange lines) --%>
.z-calendars, .z-calendars-t1, .z-calendars-t2, .z-calendars-t3, .z-calendars-b1, .z-calendars-b2, .z-calendars-b3,
.z-calendars-body, .z-calendars-inner, .z-calendars-month-header, .z-calendars-month-body {
	background: var(--sop-surface) !important;
	border-color: var(--sop-border) !important;
}
.z-calendars-month-header, .z-calendars-month-header * {
	color: var(--sop-text-muted) !important;
	font-weight: 600;
	border-color: var(--sop-border) !important;
	background: transparent !important;
}
.z-calendars-month-body td, .z-calendars-month-body th, .z-calendars-month-body div {
	border-color: var(--sop-border) !important;
}
.z-calendars-month-body td {
	color: var(--sop-text);
}
.z-calendars-day-of-month-bg td {
	background-color: var(--sop-surface) !important;
	border-color: var(--sop-border) !important;
}
.z-calendars-day-of-month-bg td.z-calendars-week-weekend, .z-calendars-week-weekend {
	background-color: var(--sop-surface-2) !important;
}
.z-calendars-day-of-month-bg td.z-calendars-week-today, .z-calendars-week-today {
	background-color: var(--sop-accent-soft) !important;
}
.calendar-toolbar {
	background: transparent;
	border: none;
}
.calendar-toolbar .arrows .t1, .calendar-toolbar .arrows .t2, .calendar-toolbar .arrows .t3,
.calendar-toolbar .arrows .b1, .calendar-toolbar .arrows .b2, .calendar-toolbar .arrows .b3,
.calendar-toolbar .arrows .cm, .calendar-toolbar .arrows .bd {
	background: transparent !important;
	border: none !important;
}
.calendar-toolbar .arrows {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	min-width: 26px;
	height: 26px;
	border: 1px solid var(--sop-border-strong);
	border-radius: var(--sop-radius);
	background: var(--sop-surface);
	color: var(--sop-text-muted);
	cursor: pointer;
}
.calendar-toolbar .arrows:hover {
	background: var(--sop-accent-soft);
	color: var(--sop-accent-text);
}
.calendar-toolbar .z-button.btn-small {
	padding: 2px 10px;
}

<%-- "Views" gadget as a grid of shortcuts --%>
.views-box .z-vlayout {
	display: grid !important;
	grid-template-columns: repeat(auto-fill, minmax(170px, 1fr));
	gap: 8px;
}
.views-box .z-vlayout-inner {
	display: block;
	padding: 0 !important;
}
.views-box a.link.z-toolbarbutton {
	display: flex !important;
	align-items: center;
	width: 100%;
	box-sizing: border-box;
	padding: 9px 10px !important;
	border: 1px solid var(--sop-border) !important;
	border-radius: var(--sop-radius);
	color: var(--sop-text);
	white-space: normal;
}
.views-box a.link.z-toolbarbutton:hover {
	border-color: var(--sop-accent) !important;
	background: var(--sop-accent-soft);
	color: var(--sop-accent-text);
}
.views-box a.link.z-toolbarbutton [class^="z-icon"] {
	color: var(--sop-accent-text);
}

<%-- gadget header: a bit more room and a stronger title --%>
.dashboard-widget.z-panel > .z-panel-head .z-panel-header,
.dashboard-widget .z-caption .z-caption-content {
	font-size: 14px;
}

.views-box a.link.z-toolbarbutton .z-toolbarbutton-content {
	white-space: normal;
	text-align: left;
}

<%-- ===================================================================== --%>
<%-- header: wider global search, user links as quiet icon buttons          --%>
<%-- ===================================================================== --%>
@media screen and (min-width: 1024px) {
	.global-search-box.z-bandbox, .global-search-box.z-bandbox > input.z-bandbox-input {
		width: 380px;
	}
}
.global-search-box.z-bandbox > input.z-bandbox-input {
	height: 30px;
	border-radius: var(--sop-radius) 0 0 var(--sop-radius);
}
.global-search-box.z-bandbox > .z-bandbox-button {
	height: 30px;
	border-radius: 0 var(--sop-radius) var(--sop-radius) 0;
}
.desktop-header .desktop-header-username.z-label {
	font-size: 12.5px;
	padding: 2px 8px;
}
.desktop-user-panel .z-separator-vertical-bar {
	display: none;
}
.desktop-user-panel a.link.z-toolbarbutton {
	padding: 2px 8px;
	border-radius: var(--sop-radius);
	color: var(--sop-text-muted);
	font-size: 12px;
}
.desktop-user-panel a.link.z-toolbarbutton:hover {
	background: var(--sop-surface-3);
	color: var(--sop-text);
}
.desktop-user-panel a.link.z-toolbarbutton .z-toolbarbutton-content::before {
	margin-right: 5px;
	<%-- ZK85Icons follows Font Awesome 5: solid glyphs need weight 900 --%>
	font-family: ZK85Icons, FontAwesome;
	font-weight: 900;
	font-size: 12px;
	opacity: .8;
}
<%-- link order in header.zul: feedback, preference, changeRole, logout (separators in between) --%>
.desktop-user-panel .z-hlayout > .z-hlayout-inner:nth-child(1) a.link .z-toolbarbutton-content::before { content: "\f1cd"; }
.desktop-user-panel .z-hlayout > .z-hlayout-inner:nth-child(3) a.link .z-toolbarbutton-content::before { content: "\f085"; }
.desktop-user-panel .z-hlayout > .z-hlayout-inner:nth-child(5) a.link .z-toolbarbutton-content::before { content: "\f362"; }
.desktop-user-panel .z-hlayout > .z-hlayout-inner:nth-child(7) a.link .z-toolbarbutton-content::before { content: "\f2f5"; }

<%-- side panel: favourites as single-line items (long names wrapped under the icon) --%>
.fav-tree-panel .z-treecell-content {
	display: flex;
	align-items: center;
	gap: 4px;
	padding: 3px 6px;
	border-radius: var(--sop-radius);
}
.fav-tree-panel .z-treecell-text {
	flex: 1;
	min-width: 0;
	overflow: hidden;
	text-overflow: ellipsis;
	white-space: nowrap;
}
.fav-tree-panel .z-treecell-text > i {
	margin-right: 6px;
	color: var(--sop-text-muted);
}
.fav-tree-panel .new-toolbarbutton {
	opacity: 0;
	transition: opacity .12s ease;
}
.fav-tree-panel .z-treerow:hover .new-toolbarbutton {
	opacity: 1;
}

<%-- ===================================================================== --%>
<%-- Status Line gadgets (AD_StatusLine): free HTML from AD_Message, so this  --%>
<%-- normalizes the usual pieces to look like the Indicators cards             --%>
<%-- ===================================================================== --%>
.statusline-gadget {
	justify-content: flex-start;
	align-items: stretch;
	gap: 4px;
	padding: 8px 6px;
	color: var(--sop-text);
	font-size: 14px;
	font-weight: 500;
}
.statusline-gadget .z-html, .statusline-gadget .z-html * {
	text-align: left !important;
}
.statusline-gadget h1, .statusline-gadget h2, .statusline-gadget h3 {
	margin: 0 0 4px;
	color: var(--sop-text);
	font-size: 28px;
	font-weight: 700;
	line-height: 1.15;
	letter-spacing: -0.02em;
	font-variant-numeric: tabular-nums;
}
.statusline-gadget h1 *, .statusline-gadget h2 *, .statusline-gadget h3 * {
	font-size: inherit;
}
.statusline-gadget div, .statusline-gadget p, .statusline-gadget span {
	margin-top: 2px !important;
	line-height: 1.4;
}
.statusline-gadget [style*="font-size: small"], .statusline-gadget [style*="font-size:small"] {
	font-size: 12px !important;
}
<%-- hard-coded colors in messages, mapped to the theme so they also read well in dark mode --%>
.statusline-gadget [style*="color: gray"], .statusline-gadget [style*="color:gray"],
.statusline-gadget [style*="color: grey"], .statusline-gadget [style*="color:grey"] {
	color: var(--sop-text-subtle) !important;
}
.statusline-gadget [style*="color: red"], .statusline-gadget [style*="color:red"] {
	color: var(--sop-danger) !important;
}
.statusline-gadget [style*="color: green"], .statusline-gadget [style*="color:green"] {
	color: var(--sop-success) !important;
}

<%-- ===================================================================== --%>
<%-- performance drill-down (WGraph): css/PAPanel.css loads after the theme   --%>
<%-- with fixed colors, so these selectors carry an extra "body"             --%>
<%-- ===================================================================== --%>
body .pa-content {
	background-color: transparent;
}
body .pa-dataGrid {
	width: 100%;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius);
	background-color: var(--sop-surface);
	color: var(--sop-text);
}
body .pa-dataGrid th, body .pa-dataGrid td {
	border-color: var(--sop-border);
	padding: 6px 8px;
}
body .pa-label, body .pa-dataGrid th {
	background-color: var(--sop-surface-2);
	color: var(--sop-text-muted);
	font-weight: 600;
}
body .pa-tdlabel {
	background-color: var(--sop-surface-2);
	color: var(--sop-text);
}
body .pa-tdcontent, body .pa-tdvalue {
	background-color: var(--sop-surface);
	color: var(--sop-text);
	font-variant-numeric: tabular-nums;
}
body .pa-hrefNode {
	color: var(--sop-accent-text);
}
<%-- billboard.js charts: axis text, grid and title follow the theme --%>
.bb text, .bb-axis text, .bb-legend-item text {
	fill: var(--sop-text-muted);
}
.bb-title {
	fill: var(--sop-text);
	font-weight: 600;
}
.bb-axis .domain, .bb-axis .tick line {
	stroke: var(--sop-border-strong);
}
.bb-grid line {
	stroke: var(--sop-border);
}
.bb-tooltip, .bb-tooltip th, .bb-tooltip td {
	background-color: var(--sop-surface);
	color: var(--sop-text);
	border-color: var(--sop-border);
}

<%-- find window: AbstractADWindowContent sets "background-color: #fff" inline --%>
.find-window.z-window {
	background-color: var(--sop-surface) !important;
}

<%-- ===================================================================== --%>
<%-- data entry windows                                                     --%>
<%-- ===================================================================== --%>
<%-- 1. form with labels above inputs (SysConfig ZK_FIELD_LABEL_ABOVE_INPUT=Y) --%>
.adwindow-form.form-label-above-input {
	--zk-input-height: 32px;
	--zk-combo-input-height: 32px;
	--zk-input-line-height: 20px;
	--zk-input-padding: 5px 10px;
}
.adwindow-form.form-label-above-input .z-row > .z-cell {
	padding: 6px 10px 8px !important;
}
.adwindow-form.form-label-above-input td.form-label-above-input div.form-label {
	margin-bottom: 4px;
}
<%-- iceblue_c forces these labels to "smaller !important" (10.8px) --%>
.adwindow-form.form-label-above-input td.form-label-above-input div.form-label > span.z-label {
	color: var(--sop-text-muted);
	font-size: 12px !important;
	font-weight: 500;
}
.adwindow-form.form-label-above-input .editor-button, .adwindow-form.form-label-above-input .z-combobox-button,
.adwindow-form.form-label-above-input .z-datebox-button, .adwindow-form.form-label-above-input .z-bandbox-button {
	height: 32px;
	min-height: 32px;
}
<%-- checkboxes: label next to the box, wrapped lines aligned with the text --%>
.adwindow-form .z-checkbox {
	display: inline-flex;
	align-items: flex-start;
	gap: 6px;
}
.adwindow-form .z-checkbox > input[type="checkbox"] {
	flex-shrink: 0;
	margin-top: 2px;
}
.adwindow-form .z-checkbox-content {
	line-height: 1.35;
}
<%-- configured label size: labels beside or above the input, and the text of checkbox fields.
     !important: iceblue_c forces the labels above the input to "smaller !important", and its
     screen-size media rules ([class*="z-"]) outweigh a plain class selector --%>
<c:if test="${sopLabelSizeOk}">
.adwindow-form .field-label.z-label,
.adwindow-form .form-label .z-label,
.adwindow-form.form-label-above-input td.form-label-above-input div.form-label > span.z-label,
.adwindow-form .z-checkbox-content {
	font-size: ${sopLabelSize}px !important;
}
</c:if>

<%-- 2. field groups (AD_FieldGroup) as card headers --%>
.adwindow-form tr:has(+ tr.z-group) > td {
	padding-bottom: 18px !important;
}
<%-- the card is the inner div: a table cell can't have margins between consecutive groups --%>
.adwindow-form tr.z-group > td.z-group-inner {
	padding: 4px 0 !important;
	border: none !important;
	background: transparent !important;
}
.adwindow-form tr.z-group .z-group-header-body {
	display: flex;
	align-items: center;
	gap: 8px;
	padding: 9px 12px;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	background: var(--sop-surface-2);
}
.adwindow-form .z-group-header .z-label {
	color: var(--sop-text);
	font-size: 13.5px;
	font-weight: 600;
	letter-spacing: 0;
	text-transform: none;
}
.adwindow-form .z-group-icon {
	color: var(--sop-text-subtle);
}
.adwindow-form tr.z-group:hover .z-group-header-body {
	border-color: var(--sop-border-strong);
}

<%-- 3. window toolbar: visual groups, Save stands out when there is something to save --%>
.adwindow-toolbar .z-separator {
	display: none;
}
.adwindow-toolbar .toolbar-button:has(.z-icon-Ignore),
.adwindow-toolbar .toolbar-button:has(.z-icon-Attachment),
.adwindow-toolbar .toolbar-button:has(.z-icon-Parent),
.adwindow-toolbar .toolbar-button:has(.z-icon-th-list) {
	position: relative;
	margin-left: 13px;
}
.adwindow-toolbar .toolbar-button:has(.z-icon-Ignore)::before,
.adwindow-toolbar .toolbar-button:has(.z-icon-Attachment)::before,
.adwindow-toolbar .toolbar-button:has(.z-icon-Parent)::before,
.adwindow-toolbar .toolbar-button:has(.z-icon-th-list)::before {
	content: "";
	position: absolute;
	left: -8px;
	top: 6px;
	bottom: 6px;
	width: 1px;
	background: var(--sop-border);
}
.adwindow-toolbar .font-icon-toolbar-button.toolbar-button:has(.z-icon-Save):not([disabled]) {
	color: var(--sop-on-accent);
	background-color: var(--sop-accent);
}
.adwindow-toolbar .font-icon-toolbar-button.toolbar-button:has(.z-icon-Save):not([disabled]):hover {
	color: var(--sop-on-accent);
	background-color: var(--sop-accent-hover);
}
<%-- record navigator (1/18) in the breadcrumb --%>
.adwindow-breadcrumb .z-toolbarbutton {
	border-radius: var(--sop-radius);
}
.adwindow-breadcrumb .breadcrumb-record-info {
	padding: 2px 8px !important;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius);
	font-variant-numeric: tabular-nums;
}

<%-- 4. grids (header row + detail tabs): quieter headers, selected row marker --%>
.adtab-grid .z-column-content, .adtab-grid .z-column-content .z-label {
	font-size: 11px;
	font-weight: 600;
	letter-spacing: .05em;
	text-transform: uppercase;
	color: var(--sop-text-muted);
}
.adtab-grid .z-grid-body tr.z-row:hover > td.z-cell {
	background-color: var(--sop-surface-2);
}
.adtab-grid .z-grid-body tr.highlight > td.z-cell:first-child {
	box-shadow: inset 3px 0 0 var(--sop-accent);
}
.adtab-grid .z-grid-body .z-cell {
	font-variant-numeric: tabular-nums;
}
.adwindow-detailpane-toolbar .z-toolbarbutton {
	border-radius: var(--sop-radius);
}

<%-- ===================================================================== --%>
<%-- header switches added by js/sop/theme-toggle.js                         --%>
<%-- ===================================================================== --%>
.desktop-user-panel .sop-header-tool {
	padding: 0 !important;
}
.desktop-user-panel a.sop-theme-toggle .z-toolbarbutton-content::before,
.desktop-user-panel a.sop-density-toggle .z-toolbarbutton-content::before {
	margin-right: 0;
	font-size: 13px;
}
.desktop-user-panel a.sop-theme-toggle[data-mode="light"] .z-toolbarbutton-content::before { content: "\f185"; }
.desktop-user-panel a.sop-theme-toggle[data-mode="dark"] .z-toolbarbutton-content::before { content: "\f186"; }
.desktop-user-panel a.sop-theme-toggle[data-mode="auto"] .z-toolbarbutton-content::before { content: "\f042"; }
.desktop-user-panel a.sop-density-toggle[data-mode="normal"] .z-toolbarbutton-content::before { content: "\f0c9"; }
.desktop-user-panel a.sop-density-toggle[data-mode="compact"] .z-toolbarbutton-content::before { content: "\f039"; }

<%-- compact density: smaller controls and tighter rows --%>
html.sop-compact {
	--zk-input-height: 22px;
	--zk-combo-input-height: 22px;
	--zk-input-line-height: 16px;
	--zk-input-padding: 2px 6px;
}
html.sop-compact .adwindow-form.form-label-above-input {
	--zk-input-height: 26px;
	--zk-combo-input-height: 26px;
	--zk-input-line-height: 18px;
	--zk-input-padding: 3px 8px;
}
html.sop-compact .adwindow-form.form-label-above-input .z-row > .z-cell {
	padding: 3px 8px 4px !important;
}
html.sop-compact .adwindow-form.form-label-above-input .editor-button,
html.sop-compact .adwindow-form.form-label-above-input .z-combobox-button,
html.sop-compact .adwindow-form.form-label-above-input .z-datebox-button,
html.sop-compact .adwindow-form.form-label-above-input .z-bandbox-button {
	height: 26px;
	min-height: 26px;
}
html.sop-compact .adtab-grid .z-grid-body .z-cell {
	padding-top: 1px;
	padding-bottom: 1px;
	line-height: 18px;
}
html.sop-compact .dashboard-widget.z-panel > .z-panel-head {
	padding: 5px 10px;
}

<%-- checkboxes in label-above forms: same height as the inputs, soft hover --%>
.adwindow-form.form-label-above-input .z-checkbox {
	align-items: center;
	min-height: 32px;
	padding: 0 8px;
	margin-left: -8px;
	border-radius: var(--sop-radius);
	box-sizing: border-box;
}
.adwindow-form.form-label-above-input .z-checkbox:hover {
	background: var(--sop-surface-2);
}
.adwindow-form.form-label-above-input .z-checkbox > input[type="checkbox"] {
	margin-top: 0;
}
html.sop-compact .adwindow-form.form-label-above-input .z-checkbox {
	min-height: 26px;
}

<%-- side help panels (Help / How to) --%>
.desktop-right-column .help-content, .desktop-right-column .help-content p {
	font-size: 13px;
	line-height: 1.5;
	color: var(--sop-text-muted);
}
.desktop-right-column .dashboard-widget > .z-panel-body {
	padding: 4px 14px 14px;
}

<%-- narrow screens: header links as icons only so they don't cover the menu button --%>
@media screen and (max-width: 1100px) {
	.desktop-user-panel a.link.z-toolbarbutton .z-toolbarbutton-content {
		font-size: 0;
	}
	.desktop-user-panel a.link.z-toolbarbutton .z-toolbarbutton-content::before {
		margin-right: 0;
		font-size: 14px;
	}
	.desktop-user-panel a.link.z-toolbarbutton {
		padding: 4px 7px;
	}
}

<%-- ===================================================================== --%>
<%-- Theme Configuration form (com.soropeza.theme.form.ThemeConfigForm)     --%>
<%-- ===================================================================== --%>
.sop-cfg-root {
	display: flex;
	flex-direction: column;
	height: 100%;
	background: var(--sop-bg);
	color: var(--sop-text);
}
.sop-cfg-header {
	padding: 16px 20px 12px;
}
.sop-cfg-title {
	display: block;
	font-size: 18px;
	font-weight: 600;
}
.sop-cfg-subtitle {
	display: block;
	margin-top: 2px;
	color: var(--sop-text-muted);
}
.sop-cfg-tabbox.z-tabbox {
	flex: 1 1 auto;
	min-height: 0;
	display: flex;
	flex-direction: column;
	background: transparent;
	border: none;
}
.sop-cfg-tabbox > .z-tabs {
	padding: 0 20px;
	background: transparent;
}
.sop-cfg-tabbox > .z-tabpanels {
	flex: 1 1 auto;
	min-height: 0;
	overflow: auto;
	background: transparent;
	border: none;
}
.sop-cfg-panel.z-tabpanel {
	padding: 16px 20px 24px;
	background: transparent;
	border: none;
}
.sop-cfg-content {
	max-width: 1080px;
}
.sop-cfg-content > .z-vlayout-inner {
	padding-bottom: 14px;
}
.sop-cfg-section {
	background: var(--sop-surface);
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	box-shadow: var(--sop-shadow-sm);
	padding: 16px 18px;
}
.sop-cfg-section-title {
	display: block;
	font-size: 14px;
	font-weight: 600;
	margin-bottom: 4px;
}
.sop-cfg-section-intro {
	display: block;
	color: var(--sop-text-muted);
	line-height: 1.5;
	margin-bottom: 8px;
}
.sop-cfg-row {
	display: flex;
	align-items: flex-start;
	gap: 24px;
	padding: 12px 0;
	border-top: 1px solid var(--sop-border);
}
.sop-cfg-section-title + .sop-cfg-row,
.sop-cfg-section-intro + .sop-cfg-row,
.sop-cfg-banner + .sop-cfg-row {
	border-top: none;
}
.sop-cfg-row-text {
	flex: 0 0 42%;
	min-width: 0;
}
.sop-cfg-row-control {
	flex: 1 1 auto;
	min-width: 0;
}
.sop-cfg-label {
	display: block;
	font-weight: 600;
}
.sop-cfg-help {
	display: block;
	margin-top: 2px;
	font-size: 12px;
	line-height: 1.45;
	color: var(--sop-text-subtle);
}
.sop-cfg-key {
	font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
	font-size: 11px;
}
.sop-cfg-banner {
	margin: 4px 0 10px;
	padding: 10px 12px;
	border-radius: var(--sop-radius);
	background: var(--sop-accent-soft);
	color: var(--sop-text);
	line-height: 1.45;
}
.sop-cfg-banner-warning {
	background: var(--sop-warning-soft);
	color: var(--sop-warning);
}
.sop-cfg-footer {
	display: flex;
	align-items: center;
	gap: 8px;
	padding: 10px 20px;
	border-top: 1px solid var(--sop-border);
	background: var(--sop-surface);
}
.sop-cfg-status {
	flex: 1 1 auto;
	color: var(--sop-text-muted);
	font-size: 12px;
}
.sop-cfg-footer .z-button.sop-cfg-save {
	background: var(--sop-accent);
	border-color: var(--sop-accent);
	color: var(--sop-on-accent);
	min-width: 96px;
}
.sop-cfg-footer .z-button.sop-cfg-save:hover {
	background: var(--sop-accent-hover);
	border-color: var(--sop-accent-hover);
}
.sop-cfg-footer .z-button.sop-cfg-secondary {
	background: var(--sop-surface);
	border: 1px solid var(--sop-border-strong);
	color: var(--sop-text);
}
.sop-cfg-footer .z-button.sop-cfg-secondary:hover {
	background: var(--sop-surface-3);
}

<%-- color field --%>
.sop-cfg-color .z-hlayout-inner {
	vertical-align: middle;
}
.sop-cfg-swatch {
	width: 28px;
	height: 28px;
	border-radius: var(--sop-radius);
	border: 1px solid var(--sop-border-strong);
}
.sop-cfg-hex.z-textbox {
	font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
	width: 96px;
}
.sop-cfg-invalid.z-textbox {
	border-color: var(--sop-danger);
	box-shadow: 0 0 0 3px var(--sop-danger-soft);
}
.sop-cfg-presets {
	display: flex;
	gap: 6px;
	padding-left: 4px;
}
.sop-cfg-preset {
	display: inline-block;
	width: 18px;
	height: 18px;
	border-radius: 50%;
	cursor: pointer;
	box-shadow: inset 0 0 0 1px rgba(0, 0, 0, 0.12);
	transition: transform 0.1s ease;
}
.sop-cfg-preset:hover {
	transform: scale(1.15);
}
.sop-cfg-presets-disabled .sop-cfg-preset {
	cursor: default;
	opacity: 0.45;
	transform: none;
}
/* Label size sample */
.sop-cfg-label-sample {
	margin-top: 10px;
	max-width: 260px;
}
.sop-cfg-label-sample-text.z-label {
	display: block;
	margin-bottom: 4px;
	color: var(--sop-text-muted);
	font-weight: 500;
}
.sop-cfg-label-sample-input {
	padding: 5px 10px;
	border: 1px solid var(--sop-border-strong);
	border-radius: var(--sop-radius);
	background: var(--sop-surface);
}

/* Sample styles gallery */
.sop-cfg-styles {
	display: grid;
	grid-template-columns: repeat(auto-fill, minmax(170px, 1fr));
	gap: 12px;
	margin-top: 12px;
}
.sop-cfg-style {
	padding: 8px 8px 10px;
	border: 1px solid var(--sop-border);
	border-radius: var(--sop-radius-lg);
	background: var(--sop-surface);
	cursor: pointer;
	transition: border-color 0.12s ease, box-shadow 0.12s ease, transform 0.12s ease;
}
.sop-cfg-style:hover {
	border-color: var(--sop-border-strong);
	box-shadow: var(--sop-shadow-md);
	transform: translateY(-1px);
}
.sop-cfg-style-selected,
.sop-cfg-style-selected:hover {
	border-color: var(--sop-accent);
	box-shadow: 0 0 0 2px var(--sop-accent-soft);
}
.sop-cfg-style-disabled {
	cursor: default;
	opacity: 0.6;
}
.sop-cfg-style-disabled:hover {
	box-shadow: none;
	transform: none;
}
.sop-cfg-style-mock {
	display: flex;
	height: 72px;
	overflow: hidden;
	border-radius: var(--sop-radius);
	border: 1px solid var(--sop-border);
}
.sop-cfg-style-hero {
	flex: 0 0 38%;
	background:
		radial-gradient(60px 50px at 0% 0%, rgba(34, 211, 238, 0.18), transparent 70%),
		linear-gradient(135deg, color-mix(in srgb, var(--sop-cfg-hero) 80%, #000) 0%, var(--sop-cfg-hero) 55%,
			color-mix(in srgb, var(--sop-cfg-hero) 70%, #fff) 100%);
}
.sop-cfg-style-window {
	flex: 1;
	display: flex;
	flex-direction: column;
	gap: 6px;
	padding: 8px 10px;
	background: var(--sop-surface-2);
}
.sop-cfg-style-tab {
	display: block;
	width: 42%;
	height: 4px;
	border-radius: 2px;
	background: var(--sop-cfg-accent);
}
.sop-cfg-style-line {
	display: block;
	height: 8px;
	border-radius: 3px;
	background: var(--sop-surface);
	border: 1px solid var(--sop-border);
}
.sop-cfg-style-button {
	display: block;
	align-self: flex-end;
	width: 40%;
	height: 12px;
	margin-top: auto;
	border-radius: 4px;
	background: var(--sop-cfg-accent);
}
.sop-cfg-style-name {
	display: block;
	margin-top: 8px;
	font-weight: 600;
	font-size: 13px;
	color: var(--sop-text);
}
.sop-cfg-style-hint {
	display: block;
	margin-top: 2px;
	font-size: 12px;
	line-height: 1.35;
	color: var(--sop-text-muted);
}
.sop-cfg-contrast {
	display: block;
	margin-top: 6px;
	font-size: 12px;
	color: var(--sop-success);
}
.sop-cfg-contrast-low {
	color: var(--sop-warning);
}

<%-- dark mode scopes --%>
.sop-cfg-scope {
	display: flex;
	align-items: center;
	gap: 16px;
	padding: 10px 0;
	border-top: 1px solid var(--sop-border);
}
.sop-cfg-scope-who {
	flex: 1 1 auto;
	min-width: 0;
}
.sop-cfg-remove.z-toolbarbutton {
	color: var(--sop-text-subtle);
}
.sop-cfg-remove.z-toolbarbutton:hover {
	color: var(--sop-danger);
	background: var(--sop-danger-soft);
}
.sop-cfg-add {
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 8px;
	margin-top: 8px;
	padding: 12px;
	border-radius: var(--sop-radius);
	background: var(--sop-surface-2);
}
.sop-cfg-add .sop-cfg-label {
	display: inline;
}

<%-- login: settings + preview --%>
.sop-cfg-login {
	display: flex;
	align-items: flex-start;
	gap: 20px;
}
.sop-cfg-login-settings {
	flex: 1 1 auto;
	min-width: 0;
}
.sop-cfg-login-settings > .z-vlayout-inner {
	padding-bottom: 14px;
}
.sop-cfg-preview-box {
	flex: 0 0 300px;
	position: sticky;
	top: 0;
}
.sop-cfg-preview {
	--sop-cfg-hero: #1e40af;
	margin-top: 6px;
	padding: 22px 20px;
	min-height: 260px;
	box-sizing: border-box;
	border-radius: var(--sop-radius-lg);
	color: #ffffff;
	background:
		radial-gradient(240px 200px at 0% 0%, rgba(34, 211, 238, 0.16), transparent 70%),
		linear-gradient(135deg,
			color-mix(in srgb, var(--sop-cfg-hero) 80%, #000) 0%,
			var(--sop-cfg-hero) 48%,
			color-mix(in srgb, var(--sop-cfg-hero) 50%, #000) 100%);
	box-shadow: var(--sop-shadow-md);
}
.sop-cfg-preview-brand {
	display: flex;
	align-items: center;
	gap: 10px;
	margin-bottom: 36px;
}
.sop-cfg-preview-logo {
	max-height: 30px;
	max-width: 120px;
}
.sop-cfg-preview-logo-white {
	filter: brightness(0) invert(1);
}
.sop-cfg-preview-logo-boxed {
	background: #ffffff;
	padding: 4px 6px;
	border-radius: 6px;
}
.sop-cfg-preview-name {
	font-weight: 600;
	font-size: 14px;
	color: #ffffff;
}
.sop-cfg-preview-title {
	display: block;
	font-size: 20px;
	font-weight: 700;
	line-height: 1.25;
	color: #ffffff;
}
.sop-cfg-preview-cards {
	display: flex;
	gap: 8px;
	margin-top: 24px;
}
.sop-cfg-preview-card {
	flex: 1 1 0;
	height: 44px;
	border-radius: 8px;
	background: rgba(255, 255, 255, 0.10);
	border: 1px solid rgba(255, 255, 255, 0.16);
}

<%-- login texts grid --%>
.sop-cfg-texts-row {
	display: grid;
	grid-template-columns: minmax(150px, 0.8fr) repeat(var(--sop-cfg-text-cols, 1), minmax(0, 1.4fr)) 56px;
	gap: 10px;
	align-items: start;
	padding: 8px 0;
	border-top: 1px solid var(--sop-border);
}
.sop-cfg-texts-head {
	border-top: none;
	font-size: 11px;
	font-weight: 600;
	letter-spacing: 0.04em;
	text-transform: uppercase;
	color: var(--sop-text-muted);
}
.sop-cfg-texts-row > .z-checkbox {
	justify-self: center;
	margin-top: 6px;
}
.sop-cfg-texts + .z-button {
	margin-top: 10px;
}

@media screen and (max-width: 900px) {
	.sop-cfg-row, .sop-cfg-login {
		flex-direction: column;
		gap: 8px;
	}
	.sop-cfg-row-text {
		flex-basis: auto;
	}
	.sop-cfg-preview-box {
		position: static;
		flex-basis: auto;
		width: 100%;
	}
	.sop-cfg-texts-row {
		grid-template-columns: 1fr;
	}
}
