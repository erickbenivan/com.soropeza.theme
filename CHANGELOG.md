# Changelog

All notable changes to this project. The 2Pack (`2pack/2Pack_<version>.zip`) keeps the version in which it
last changed; the bundle version (`13.0.0`) tracks the iDempiere release it targets.

## [1.0.1] - 2026-12-10

Only the jar changes. The 2Pack is still `2Pack_1.0.0.zip`: to upgrade from 1.0.0, replace the jar and
restart, without importing the 2Pack again.

### Login
- SSO button styled as a full-width secondary button, placed after the OK button with a divider line
  (one line even with several SSO providers). Contributed by @erickbenivan (#2).
- Forgot password, change password and MFA panels: the title shows again, rows whose fields are all
  hidden no longer leave gaps, the stray lock icon is gone, and the icon-only OK / Cancel buttons show
  their translated label (#2).
- Hidden checkboxes no longer break the grouped checkbox box: in the MFA panel the "Register this device"
  row stuck to the validation code field (or an empty box border showed above it).

### Documentation
- Short READMEs for end users, and the technical guide in English and Spanish (`docs/TECHNICAL.md`,
  `docs/TECHNICAL.es.md`).
- Uninstall steps: turn off dark mode, the split login and the gadgets before removing the jar.

## [1.0.0] - 2026-12-07

First release for iDempiere 13 (ZK 10.3), as a fragment of `org.adempiere.ui.zk` layered on top of the
default `iceblue_c` theme.

### Theme
- Design tokens (`--sop-*`) mapped onto the ZK and iDempiere CSS variables: neutral palette, one accent
  color, 1px borders, rounded corners, focus ring, WCAG AA contrast for every token.
- Restyled header, toolbar, tabs, grids, field groups (as cards), dialogs, find window, report viewer
  parameters, info windows and menus.
- Data windows designed for `ZK_FIELD_LABEL_ABOVE_INPUT=Y`: 32px inputs, quieter labels, collapsible
  field group cards, Save highlighted when there are changes.
- Optional dark variant (`/css/modern-dark.css.dsp`) by user, role or organization through Theme
  Customization.
- Header buttons: light / dark / automatic and normal / compact density, kept per browser, with
  tooltips in the session language. The script URL carries the plugin version (`?v=`) so browsers
  drop the cached copy on upgrade.
- Accent color from SysConfig `SOP_THEME_ACCENT_COLOR`, with the other shades derived in light and dark.
- Field label size from SysConfig `SOP_THEME_LABEL_FONT_SIZE` (11–16 px). Labels above the input now
  get the intended 12px instead of the 10.8px forced by `iceblue_c`.

### Login
- Restyled login card.
- Optional split-screen login with a brand panel: color, logo, eleven texts per language (AD_Message),
  each one can be hidden. The panel follows the language selected in the login card.
- Role selection, forgot password, change password and MFA panels use the same full-width buttons as
  the login card.

### Dashboard
- Gadgets Indicators, Pending documents and Performance, following the role's data access.
- Tested on 500k orders, 1M invoices and 300k shipments and payments: explicit row limits, union branch
  pruning on `RV_Unprocessed`, and goals recalculated in the background instead of while rendering.
  Optional indexes documented in the technical guide (`docs/TECHNICAL.md`).
- Gadgets created from the configuration form get their name translated to every system language.

### Theme Configuration form
- One screen for every setting: appearance, dark mode scopes, login, login texts, dashboard gadgets.
- Eight sample styles (accent + login color) with a mini preview; all keep WCAG AA button text.
- System settings read-only from other tenants; saving only writes what changed.
- 2Pack with the `SOP` entity type, the form, its menu entry and the login texts.

### Known limitations
- Importing the 2Pack again puts the login panel color and the login texts back to their defaults
  (the 2Pack carries them). Set them again from the form after a re-import.

[1.0.1]: https://github.com/sergioropeza/com.soropeza.theme/releases/tag/v1.0.1
[1.0.0]: https://github.com/sergioropeza/com.soropeza.theme/releases/tag/v1.0.0
