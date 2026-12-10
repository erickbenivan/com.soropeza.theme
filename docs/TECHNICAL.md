# Soropeza Theme: technical guide

*[Leer en español](TECHNICAL.es.md)*

For administrators and developers. End users only need the [README](../README.md): every option below
can be set from the **Theme Configuration** form. This guide explains where each option is stored and
how to set it by hand.

- [How it works](#how-it-works)
- [Building and installing](#building-and-installing)
- [Theme Configuration form](#theme-configuration-form)
- [Accent color](#accent-color)
- [Dark mode](#dark-mode)
- [Header buttons](#header-buttons)
- [Split-screen login](#split-screen-login)
- [Data entry windows](#data-entry-windows)
- [Dashboard gadgets](#dashboard-gadgets)
- [Recommended indexes for large databases](#recommended-indexes-for-large-databases)
- [Compared with other themes](#compared-with-other-themes)

## How it works

The plugin is an OSGi fragment of `org.adempiere.ui.zk`. It layers on top of the default `iceblue_c`
theme instead of replacing it: the styling overrides the ZK 10.3 and iDempiere CSS variables from
`iceblue_c/css/fragment/custom.css.dsp`, the extension point the stock theme loads last. The dark variant
is `/css/modern-dark.css.dsp`, and the header buttons come from `js/sop/theme-toggle.js`.

The only Java classes are the configuration form and the loader of the Performance gadget: no activator,
no OSGi services. Every color comes from the `--sop-*` tokens at the top of `custom.css.dsp` (and their
counterparts in `modern-dark.css.dsp`).

## Building and installing

1. Build: `mvn verify` (Maven 3.9 or later, or export from Eclipse). Produces
   `target/com.soropeza.theme-<version>.jar`.
2. Install the jar like any fragment (Felix console, or `plugins/` + `bundles.info`) and **restart** the
   server: fragments attach to the host `org.adempiere.ui.zk` at startup.
3. Reload the browser clearing the cache (Ctrl+Shift+R).
4. As System, import `2pack/2Pack_1.0.0.zip` from the **Pack In** window (a fragment cannot apply it by
   itself at startup). It creates the `SOP` entity type, the **Theme Configuration** form, its menu entry,
   the 11 login texts (English + `es_CO`) and the SysConfig `SOP_LOGIN_HERO_COLOR`.

**Command line:** `RUN_ApplyPackInFromFolder.sh` only applies zips named
`yyyymmddHHMM_<ClientValue>_<description>.zip`, so copy the 2Pack first as, for example,
`202611090000_SYSTEM_SoropezaTheme.zip`. The Pack In window accepts `2Pack_1.0.0.zip` as is.

**Re-importing** the 2Pack puts the login panel color and the login texts back to their defaults, because
the package carries them. Set them again from the form afterwards.

**Uninstall:** first turn off, in Theme Configuration, everything that points to files of the bundle,
and save: dark mode in every scope (Theme Customization keeps `/css/modern-dark.css.dsp`), the split
login (the `zul/login/login.zul` → `modern-login.zul` detail) and the three gadgets (their
`ZulFilePath` is inside the bundle). Then remove the bundle and restart. The theme goes back to the
stock `iceblue_c`; the form, messages and remaining records stay in the database.

## Theme Configuration form

Menu **Application Dictionary → Theme Configuration**. It writes to the standard places, which remain
where each setting is stored:

| Tab | Options | Stored in | Level |
|---|---|---|---|
| Appearance | Sample styles, accent color with a contrast check, labels above the fields, field label size | SysConfig `SOP_THEME_ACCENT_COLOR`, `ZK_FIELD_LABEL_ABOVE_INPUT`, `SOP_THEME_LABEL_FONT_SIZE` | System / tenant |
| Dark mode | For everyone, by role or by user, and by organization | Theme Customization (`AD_UserDef_Theme`) | Tenant |
| Login | Split screen, left panel, color, logo, with a preview | Theme Customization; SysConfig `APPLICATION_LOGIN_LEFT_PANEL_SHOWN`, `SOP_LOGIN_HERO_COLOR`, `ZK_LOGO_LARGE`, `SOP_LOGIN_HERO_LOGO_WHITE` | System |
| Login texts | The 11 texts of the panel in every system language, and which ones are hidden | Message (`AD_Message` and its translations) | System |
| Dashboard | The three gadgets of the plugin | Dashboard Content (`PA_DashboardContent`) | Tenant |

System settings are edited with a System tenant role; from another tenant they are shown read-only.
Saving only writes what changed. Pack In grants access to the role that imports it; for tenant roles, run
**Role Access Update** or grant access to the form by hand.

## Accent color

SysConfig `SOP_THEME_ACCENT_COLOR` (System tenant) with a hex color, e.g. `#0F766E`. The hover, soft
background, selection and focus shades are derived from it, in light and dark mode. Empty or invalid means
the default blue (`#2563eb`). It shows after a browser reload.

## Dark mode

Menu **Application Dictionary → Theme Customization** (window `User defined Theme`, table
`AD_UserDef_Theme`), new record:

| Field | Value |
|---|---|
| Name | anything, e.g. `Dark mode` |
| Theme | `iceblue_c` |
| Stylesheet | `/css/modern-dark.css.dsp` |
| User / Role | who it applies to (empty = everyone) |
| Organization | `*`, unless you want to limit it to one organization |

It applies on the next login. When several records match a user, only the most specific one applies
(user, then role, then organization). The login screen stays light.

## Header buttons

Two buttons next to the user name: theme (light → dark → automatic, following the operating system) and
density (normal / compact). The choice is kept in the user's browser (`localStorage`), not in the
database, and wins over the dark mode set by the administrator.

## Split-screen login

The login card is always restyled. To add the brand panel on its left by hand, log in as **System** and
create a **Theme Customization** record in the System tenant:

| Field | Value |
|---|---|
| Name | `Modern login` |
| Theme | `iceblue_c` |
| User / Role | empty |
| Organization | `*` |

with one detail line (tab **Theme Customization Detail**):

| Current Value | New Value |
|---|---|
| `zul/login/login.zul` | `zul/login/modern-login.zul` |

Then run **Cache Reset**: iDempiere caches that the login had no customization. The panel shows the real
iDempiere name, subtitle and version; its texts follow the language chosen in the login card and change
with it. On screens narrower than 1024px it is hidden and only the card remains.

**Hide it:** deactivate the "Modern login" record, or use the standard SysConfig
`APPLICATION_LOGIN_LEFT_PANEL_SHOWN` (`Y` shown, `H` collapsed, `I` hidden).

**Texts:** each text is a message in the **Message** window (`AD_Message`), translatable from its
Translation tab. If the message does not exist the default text is used; if its text is `-`, that element
is hidden. A card whose title and text are both `-` is not shown; if all three are, the row disappears.

| Message | Element | Default |
|---|---|---|
| `SOP_LoginHeroName` | Name next to the logo | iDempiere |
| `SOP_LoginHeroSubtitle` | Line under the name | Smart Suite ERP, CRM and SCM |
| `SOP_LoginHeroBadge` | Small badge | Open source · GPL v2 |
| `SOP_LoginHeroTitle` | Headline | Your whole business, in one system |
| `SOP_LoginHeroText` | Lead | Open source ERP, CRM and SCM… |
| `SOP_LoginHeroCard1Title` / `SOP_LoginHeroCard1Text` | Card 1 | Finance |
| `SOP_LoginHeroCard2Title` / `SOP_LoginHeroCard2Text` | Card 2 | Sales and purchasing |
| `SOP_LoginHeroCard3Title` / `SOP_LoginHeroCard3Text` | Card 3 | Inventory |

**Logo and color (SysConfig, System tenant):**

| SysConfig | Use |
|---|---|
| `ZK_LOGO_LARGE` | Standard iDempiere: large logo (URL or `~./` path). Shown whole: in its own colors on a white box, or white without the box. |
| `SOP_LOGIN_HERO_LOGO_WHITE` | `Y`/`N`: paint the logo white. Default `Y` with the iDempiere logo and `N` with your own. Use `Y` only with a transparent PNG/SVG: an opaque background turns into a white square. |
| `SOP_LOGIN_HERO_COLOR` | Base color of the panel in hex, e.g. `#0F766E`. Default `#1E40AF`. |

The texts and SysConfig of the panel are read straight from the database on every login page load:
changes show on reload, without Cache Reset.

## Data entry windows

The theme is designed for labels **above** each field, a native iDempiere option: SysConfig
`ZK_FIELD_LABEL_ABOVE_INPUT` = `Y` (tenant level, so each tenant decides). With it:

- 32px inputs, small grey labels and more room between rows;
- field groups (`AD_FieldGroup`, Collapse type) look like collapsible cards;
- the toolbar is split into groups and **Save** is highlighted when there are changes to save;
- grids get quiet headers and a marker on the selected row.

Without the SysConfig, windows keep the label on the left and the rest of the styling still applies.

**Field label size:** SysConfig `SOP_THEME_LABEL_FONT_SIZE` (System tenant), the font size in px of the
field labels in data windows, beside or above the input, and of the text of checkbox fields. Accepted
values: 11 to 16; empty or any other value means the theme default (12px above the field, 13px beside it).

## Dashboard gadgets

Registered in the **Dashboard Content** window (per tenant, role or user) with the **Zul File Path**
field, or turned on from the Dashboard tab of Theme Configuration:

| Gadget | Zul File Path | Shows |
|---|---|---|
| Indicators | `/zul/sop/kpi.zul` | Sales orders today (vs. yesterday), invoiced this month in the accounting currency (vs. the same days of last month), completed orders with lines to deliver, and pending workflow activities. The first three cards open the records. |
| Pending documents | `/zul/sop/pending.zul` | Latest documents not completed yet (drafted, in progress, invalid, waiting, approved). Orders, invoices, shipments and payments with business partner and amount, plus every other document table through `RV_Unprocessed`. A click opens the document. |
| Performance | `/zul/sop/performance.zul` | The same goals as the standard Performance gadget (`MGoal`), as progress bars instead of gauges. A click opens the detail. |

All of them follow the role's data access and show in Spanish or English depending on the session
language. With the row layout of the dashboard, Indicators works best alone in its row (own Line).

Performance shows the stored value of each goal and recalculates in the background the ones older than
30 minutes (SysConfig `ZK_DASHBOARD_PERFORMANCE_REFRESH_INTERVAL`); the new value shows on the next load.
The standard Performance gadget recalculates them while rendering the dashboard instead: with a heavy
measure (e.g. GardenWorld's "Open Invoices" over a million invoices) the Home tab stays on "Processing"
for minutes. Goal names are shown as stored, because `PA_Goal` is not translatable in iDempiere.

## Recommended indexes for large databases

Measured with 500 thousand orders, 1 million invoices and 300 thousand shipments and payments: the
gadgets work without extra indexes, but each query scans its whole table (0.2–1 s each). With these
indexes they drop to milliseconds. They are optional and the plugin does not create them: have a DBA
apply them, in PostgreSQL:

```sql
-- Indicators: orders today, invoiced this month, orders to deliver
CREATE INDEX sop_order_date ON c_order (ad_client_id, dateordered);
CREATE INDEX sop_invoice_date ON c_invoice (ad_client_id, dateinvoiced);
CREATE INDEX sop_orderline_todeliver ON c_orderline (c_order_id)
  WHERE qtyordered > qtydelivered AND m_product_id IS NOT NULL;

-- Pending documents: only the documents not completed are indexed (a tiny share of each table)
CREATE INDEX sop_order_pending ON c_order (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_invoice_pending ON c_invoice (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_inout_pending ON m_inout (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_payment_pending ON c_payment (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
```

| Query | Without index | With index |
|---|---|---|
| Sales orders today | 180–200 ms | 0.5 ms |
| Invoiced this month | 770–1000 ms | 125 ms (the rest is `currencyBase()` per invoice) |
| Orders to deliver | 475–530 ms | 165–195 ms |
| Pending documents (per table) | 37–390 ms | 0.1–0.3 ms |

The partial indexes of Pending documents only help while their status list matches the gadget's. What
stays slow with a lot of data is core: the **Activities** gadget counts the unprocessed documents over
`RV_Unprocessed` (~0.7 s) on every load.

## Compared with other themes

Most theme plugins ship a complete theme (or a set of fixed color variants, like the community
[Theme Pack](https://wiki.idempiere.org/en/Plugin:_Theme_Pack)) that replaces the default one through
`ZK_THEME`. This plugin layers on top of the default `iceblue_c` instead, so core fixes to that theme keep
arriving, and it goes beyond colors:

- any accent color, with the hover, selection and focus shades derived from it, and a WCAG contrast check;
- dark mode assigned by the administrator (everyone, role, user, organization), plus a per-user switch;
- a split-screen login with your brand panel, texts per language and logo;
- three dashboard gadgets (indicators, pending documents, goals) tested on a database with millions of
  documents;
- everything configurable from one form, stored in the standard places (SysConfig, Message, Theme
  Customization, Dashboard Content).
