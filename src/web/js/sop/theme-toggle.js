/*
 * Soropeza Theme for iDempiere - light/dark and density switch.
 *
 * Runs only in the browser: the choice is kept in localStorage, nothing is sent to the server.
 *   theme:   "light" | "dark" | "auto" (follows the OS); no value = whatever the administrator
 *            configured (Theme Customization stylesheet /css/modern-dark.css.dsp).
 *   density: "compact" | "normal".
 * Dark mode loads the same modern-dark.css.dsp the administrator option uses.
 * Two small buttons are appended after the header links (Support | Preferences | Change Role | Log Out).
 */
(function () {
	var KEY_THEME = 'sop.theme.mode';
	var KEY_DENSITY = 'sop.theme.density';
	var DARK_HREF = 'modern-dark.css.dsp';
	var TEXT_ES = {
		light: 'Tema: claro (clic para oscuro)',
		dark: 'Tema: oscuro (clic para automático)',
		auto: 'Tema: automático, según el sistema (clic para claro)',
		normal: 'Densidad: normal (clic para compacta)',
		compact: 'Densidad: compacta (clic para normal)'
	};
	var TEXT_EN = {
		light: 'Theme: light (click for dark)',
		dark: 'Theme: dark (click for automatic)',
		auto: 'Theme: automatic, follows the OS (click for light)',
		normal: 'Density: normal (click for compact)',
		compact: 'Density: compact (click for normal)'
	};
	// language of the iDempiere session (ZK sets zk.LAN_TAG from it), else the browser's
	function text(key) {
		var lang = (window.zk && zk.LAN_TAG) || navigator.language || '';
		return (lang.toLowerCase().indexOf('es') === 0 ? TEXT_ES : TEXT_EN)[key];
	}

	function read(key) {
		try { return window.localStorage.getItem(key); } catch (e) { return null; }
	}
	function write(key, value) {
		try { window.localStorage.setItem(key, value); } catch (e) { /* private mode */ }
	}
	function osDark() {
		return !!(window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches);
	}
	function isDesktop() {
		return !!document.querySelector('.desktop-layout');
	}
	// dark stylesheet links added by the server (administrator setting), not by this script
	function serverDarkLinks() {
		var all = document.querySelectorAll('link[href*="' + DARK_HREF + '"]');
		var list = [];
		for (var i = 0; i < all.length; i++)
			if (!all[i].classList.contains('sop-dark-link'))
				list.push(all[i]);
		return list;
	}
	function darkHref() {
		var theme = document.querySelector('link[href*="/theme.css.dsp"]');
		// .../theme/iceblue_c/css/theme.css.dsp -> .../theme/iceblue_c/css/modern-dark.css.dsp
		return theme ? theme.href.replace(/theme\.css\.dsp.*$/, DARK_HREF) : null;
	}

	// link.disabled is not reliable before the sheet loads: switch it through the media query
	function setActive(link, active) {
		link.media = active ? 'all' : 'not all';
	}

	function currentTheme() {
		var pref = read(KEY_THEME);
		if (pref === 'light' || pref === 'dark' || pref === 'auto')
			return pref;
		// no choice yet: show what the administrator configured
		return serverDarkLinks().length > 0 ? 'dark' : 'light';
	}

	function applyTheme() {
		if (!isDesktop())
			return;   // the login page keeps its own light design
		var pref = currentTheme();
		var dark = pref === 'dark' || (pref === 'auto' && osDark());
		var server = serverDarkLinks();
		for (var i = 0; i < server.length; i++)
			setActive(server[i], dark);
		var own = document.querySelector('link.sop-dark-link');
		if (dark && server.length === 0 && !own) {
			var href = darkHref();
			if (href) {
				own = document.createElement('link');
				own.rel = 'stylesheet';
				own.className = 'sop-dark-link';
				own.href = href;
				document.head.appendChild(own);
			}
		} else if (own) {
			setActive(own, dark && server.length === 0);
		}
		document.documentElement.classList.toggle('sop-dark', dark);
	}

	function applyDensity() {
		document.documentElement.classList.toggle('sop-compact', read(KEY_DENSITY) === 'compact');
	}

	function updateButtons() {
		var t = document.querySelector('.sop-theme-toggle');
		if (t) {
			var pref = currentTheme();
			t.setAttribute('data-mode', pref);
			t.title = text(pref);
		}
		var d = document.querySelector('.sop-density-toggle');
		if (d) {
			var density = read(KEY_DENSITY) === 'compact' ? 'compact' : 'normal';
			d.setAttribute('data-mode', density);
			d.title = text(density);
		}
	}

	function button(cls, onClick) {
		var wrap = document.createElement('div');
		wrap.className = 'z-hlayout-inner sop-header-tool';
		var a = document.createElement('a');
		a.className = 'desktop-header-font link z-toolbarbutton ' + cls;
		a.setAttribute('role', 'button');
		a.setAttribute('tabindex', '0');
		a.innerHTML = '<span class="z-toolbarbutton-content"></span>';
		a.addEventListener('click', onClick);
		a.addEventListener('keydown', function (e) {
			if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onClick(); }
		});
		wrap.appendChild(a);
		return wrap;
	}

	function installButtons() {
		var links = document.querySelector('.desktop-user-panel .z-hlayout');
		if (!links || links.querySelector('.sop-theme-toggle'))
			return;
		links.appendChild(button('sop-theme-toggle', function () {
			var next = { light: 'dark', dark: 'auto', auto: 'light' }[currentTheme()];
			write(KEY_THEME, next);
			applyTheme();
			updateButtons();
		}));
		links.appendChild(button('sop-density-toggle', function () {
			write(KEY_DENSITY, read(KEY_DENSITY) === 'compact' ? 'normal' : 'compact');
			applyDensity();
			updateButtons();
		}));
		updateButtons();
	}

	function refresh() {
		applyDensity();
		applyTheme();
		installButtons();
	}

	// ZK builds the desktop after page load and may rebuild the header: watch for it
	var pending = false;
	var observer = new MutationObserver(function () {
		if (pending) return;
		pending = true;
		window.requestAnimationFrame(function () {
			pending = false;
			refresh();
		});
	});
	function start() {
		refresh();
		observer.observe(document.body, { childList: true, subtree: true });
		if (window.matchMedia) {
			var mq = window.matchMedia('(prefers-color-scheme: dark)');
			if (mq.addEventListener)
				mq.addEventListener('change', applyTheme);
		}
	}
	if (document.readyState === 'loading')
		document.addEventListener('DOMContentLoaded', start);
	else
		start();
})();
