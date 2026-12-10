# Soropeza Theme for iDempiere

*[Leer en español](README.es.md)*

A modern look for iDempiere 13: one accent color, optional dark mode, a branded login screen and
dashboard gadgets. Everything is set from a single screen, with no CSS or SQL.

![Dashboard](docs/images/dashboard-light.jpg)

| Split-screen login | Dark mode |
|---|---|
| ![Login](docs/images/login.jpg) | ![Dark mode](docs/images/dashboard-dark.jpg) |
| **Data window, labels above the fields** | **Theme Configuration: sample styles** |
| ![Data window](docs/images/window.jpg) | ![Theme Configuration](docs/images/config-styles.jpg) |

## Why this theme

- **It keeps the default theme.** It sits on top of `iceblue_c` instead of replacing it, so core fixes
  keep arriving.
- **Your colors, not a fixed palette.** Pick any accent color and the other shades follow, with a
  readability (WCAG contrast) check.
- **More than colors.** Dark mode by user or role, your brand on the login, and dashboard gadgets that
  stay fast with millions of documents.

## Requirements

iDempiere 13 with the default `iceblue_c` theme.

## Installation

1. Download the `.jar` and `2Pack_1.0.0.zip` from the
   [latest release](https://github.com/sergioropeza/com.soropeza.theme/releases/latest).
2. Copy the jar to the server's `plugins/` folder (or install it from the Felix console) and **restart**
   the server.
3. Log in as **System** and import `2Pack_1.0.0.zip` from the **Pack In** window.
4. Reload the browser with **Ctrl+Shift+R**.

To uninstall, first turn off dark mode, the split login and the gadgets in Theme Configuration and
save (they point to files inside the jar). Then remove the jar and restart: iDempiere goes back to
its standard look.

## Configuration

Open **Application Dictionary → Theme Configuration**. Nothing changes until you press **Save**.

| Tab | What you can do |
|---|---|
| **Appearance** | Pick one of eight sample styles or your own accent color; labels above the fields; label size. |
| **Dark mode** | Turn dark mode on for everyone, a role or a user. |
| **Login** | Split-screen login with your color and logo, with a preview. |
| **Login texts** | The texts of the login panel, in every language, or hide them. |
| **Dashboard** | Turn on the Indicators, Pending documents and Performance gadgets. |

Some options belong to the System tenant and apply to every company: open the form with a System role to
change them. To give other roles access to the form, run **Role Access Update**.

**Each user** can switch between light, dark and automatic, and between normal and compact density, with
the two buttons next to their name.

## Good to know

- Color changes show after reloading the browser (Ctrl+Shift+R); dark mode and gadgets on the next login.
- Importing the 2Pack again resets the login color and texts: set them again from the form.
- Some forms paint their own colors and may stay light in dark mode.
- If another plugin also provides `iceblue_c/css/fragment/custom.css.dsp`, only one of them is loaded.

## More

- [Technical guide](docs/TECHNICAL.md): where each setting is stored, manual setup, indexes for large
  databases.
- [Changelog](CHANGELOG.md)
- License: GPL-2.0-or-later.
