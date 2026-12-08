<%@ page contentType="text/css;charset=UTF-8" %>
<%@ taglib uri="http://www.zkoss.org/dsp/web/core" prefix="c" %>
<%@ taglib uri="http://www.idempiere.org/dsp/web/util" prefix="u" %>
<%--
  Soropeza Theme for iDempiere - dark variant.

  Not loaded by default. Enable it per user, role or org from the
  "Theme Customization" menu (window "User defined Theme", AD_UserDef_Theme):
    Theme = iceblue_c, Stylesheet = /css/modern-dark.css.dsp

  It is loaded after theme.css.dsp, so redefining the --sop-* tokens is enough
  for everything mapped in fragment/custom.css.dsp. The rest of the file patches
  places where iDempiere sets light colors inline from Java.
--%>
:root {
	color-scheme: dark;

	--sop-accent: #2f6fe0;
	--sop-accent-hover: #3d7cf0;
	--sop-accent-active: #2a62c8;
	--sop-accent-text: #7eaaff;
	--sop-on-accent: #ffffff;
	--sop-accent-soft: rgba(110, 160, 255, 0.10);
	--sop-accent-selected: rgba(110, 160, 255, 0.20);
	--sop-focus-ring: 0 0 0 3px rgba(110, 160, 255, 0.30);

	--sop-bg: #0f1216;
	--sop-surface: #161a20;
	--sop-surface-2: #1b2028;
	--sop-surface-3: #212732;
	--sop-row-stripe: #181c23;
	--sop-border: #2a313c;
	--sop-border-strong: #3a4350;

	--sop-text: #e4e7ec;
	--sop-text-muted: #a2abb8;
	--sop-text-subtle: #8a94a3; <%-- 4.9:1 on every surface (WCAG AA) --%>

	--sop-danger: #f97066;
	--sop-danger-soft: rgba(249, 112, 102, 0.12);
	--sop-warning: #fdb022;
	--sop-warning-soft: rgba(253, 176, 34, 0.12);
	--sop-success: #47cd89;
	--sop-success-soft: rgba(71, 205, 137, 0.12);
	--sop-highlight: rgba(253, 176, 34, 0.28);

	--sop-scroll-thumb: #3a4350;
	--sop-scroll-thumb-hover: #4b5563;
	--sop-tooltip-bg: #2a313c;
	--sop-tooltip-text: #e4e7ec;
	--sop-mask: rgba(0, 0, 0, 0.55);

	--sop-shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.30);
	--sop-shadow-md: 0 6px 16px rgba(0, 0, 0, 0.40), 0 1px 3px rgba(0, 0, 0, 0.30);
	--sop-shadow-lg: 0 20px 48px rgba(0, 0, 0, 0.55), 0 2px 6px rgba(0, 0, 0, 0.35);
}

<%-- accent from SysConfig SOP_THEME_ACCENT_COLOR (same check as fragment/custom.css.dsp) --%>
<c:set var="sopAccent" value="${c:trim(u:sysConfig('SOP_THEME_ACCENT_COLOR', ''))}"/>
<c:set var="sopAccentOk" value="${c:startsWith(sopAccent, '#') and (c:length(sopAccent) == 7 or c:length(sopAccent) == 4)}"/>
<c:if test="${sopAccentOk}"><c:forEach var="i" begin="1" end="${c:length(sopAccent) - 1}"><c:if test="${c:indexOf('0123456789abcdefABCDEF', c:substring(sopAccent, i, i + 1)) < 0}"><c:set var="sopAccentOk" value="${false}"/></c:if></c:forEach></c:if>
<c:if test="${sopAccentOk}">
:root {
	--sop-accent: ${sopAccent};
	--sop-accent-hover: color-mix(in srgb, ${sopAccent} 88%, #ffffff);
	--sop-accent-active: color-mix(in srgb, ${sopAccent} 85%, #000000);
	--sop-accent-text: color-mix(in srgb, ${sopAccent} 55%, #ffffff);
	--sop-accent-soft: color-mix(in srgb, ${sopAccent} 12%, transparent);
	--sop-accent-selected: color-mix(in srgb, ${sopAccent} 22%, transparent);
	--sop-focus-ring: 0 0 0 3px color-mix(in srgb, ${sopAccent} 32%, transparent);
}
</c:if>

<%-- inline light backgrounds set from Java (DateRangeEditor, LinkWindow, WChat, find window, Mask...) --%>
[style*="background: white"], [style*="background-color: white"],
[style*="background-color: #fff"], [style*="background-color:#fff"],
[style*="background-color: #FFF"], [style*="background-color: #e4e4e4"],
<%-- browsers normalize inline colors set from JavaScript to rgb() --%>
[style*="background-color: rgb(255, 255, 255)"], [style*="background: rgb(255, 255, 255)"],
[style*="background-color: rgb(228, 228, 228)"] {
	background: var(--sop-surface) !important;
}
[style*="color:black"], [style*="color: black"],
[style*="color: #000000"], [style*="color:#000000"], [style*="color: #000;"], [style*="color:#000;"],
[style*=" color: rgb(0, 0, 0)"], [style^="color: rgb(0, 0, 0)"] {
	color: var(--sop-text) !important;
}

<%-- process logs use <font color="#0000FF"> --%>
font[color="#0000FF" i], font[color="#00F" i], font[color="blue" i], font[color="#000080" i], font[color="navy" i] {
	color: var(--sop-accent-text) !important;
}
font[color="#FF0000" i], font[color="#F00" i],
[style*="color: red"], [style*="color:red"], font[color="red"] {
	color: var(--sop-danger) !important;
}

<%-- native form controls and iframes --%>
input, textarea, select {
	color: var(--sop-text);
}
input::placeholder, textarea::placeholder {
	color: var(--sop-text-subtle);
}
.z-textbox, .z-decimalbox, .z-intbox, .z-longbox, .z-doublebox,
.z-datebox-input, .z-timebox-input, .z-combobox-input, .z-bandbox-input,
.z-spinner-input, .z-doublespinner-input, .z-chosenbox, textarea {
	background-color: var(--sop-surface);
	color: var(--sop-text);
}
.z-combobox-button, .z-bandbox-button, .z-datebox-button, .z-timebox-button,
.z-spinner-button, .z-doublespinner-button {
	background-color: var(--sop-surface);
}

<%-- default iDempiere header logo is black text: invert it, keeping the blue hue.
     Only the stock image, so tenant logos are left alone. --%>
img[src*="/theme/iceblue_c/images/header-logo.png"] {
	filter: invert(1) hue-rotate(180deg) brightness(1.1);
}

<%-- PNG toolbar/menu icons drawn for light backgrounds --%>
.toolbar-button img, .menu-href img, .z-tab-image, .z-treecell img {
	filter: brightness(1.15) contrast(.95);
}

<%-- HTML gadgets and help text often carry their own black text --%>
.help-content, .help-content p, .z-html {
	color: var(--sop-text);
}
