// The head of /console-boot.js. The server answers GET /console-boot.js
// with this file followed by the boot object as JSON and ");" (with every
// "<" in the JSON written as <), so the script runs as
// (function (boot) { ... })({...});
// It runs synchronously in <head> before the first paint: it sets the
// language, the direction and the theme on <html>, applies the
// accessibility settings and the sidebar width this browser keeps (the
// same keys and rules as src/lib/util/storage.ts, src/lib/shell/a11y.svelte.ts
// and src/lib/shell/nav-model.ts), and starts the strings and bootstrap
// requests. It must stay small, free of dependencies, and must not throw
// when storage is blocked. API-NEEDS.md lists the boot object's members.
(function (boot) {
    var root = document.documentElement;
    var VARS = {
        bgPrimary: '--bg-primary', bgSecondary: '--bg-secondary', bgTertiary: '--bg-tertiary',
        bgElevated: '--bg-elevated', textPrimary: '--text-primary', textSecondary: '--text-secondary',
        accentBlue: '--accent-blue', accentBlueHover: '--accent-blue-hover', accentBlueMuted: '--accent-blue-muted',
        accentGreen: '--accent-green', accentGreenHover: '--accent-green-hover', accentGreenMuted: '--accent-green-muted',
        accentRed: '--accent-red', accentRedHover: '--accent-red-hover', accentRedMuted: '--accent-red-muted',
        accentYellow: '--accent-yellow', accentYellowHover: '--accent-yellow-hover', accentYellowMuted: '--accent-yellow-muted',
        accentPurple: '--accent-purple', accentPurpleHover: '--accent-purple-hover', accentPurpleMuted: '--accent-purple-muted',
        borderPrimary: '--border-primary', borderSecondary: '--border-secondary'
    };
    function get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } }
    root.lang = boot.lang;
    root.dir = boot.dir;
    root.setAttribute('data-theme-mode', boot.theme_mode);
    var choice = get('neopbx_theme_choice');
    var mode = boot.theme_mode;
    if ((choice === 'light' || choice === 'dark') && boot.palettes[choice]) {
        root.setAttribute('data-theme-default', boot.theme_mode);
        root.setAttribute('data-theme-mode', choice);
        mode = choice;
        var p = boot.palettes[choice];
        for (var k in VARS) { if (p[k]) root.style.setProperty(VARS[k], p[k]); }
    }
    var theme = mode === 'dark' ? 'dark' : 'light';
    if (mode === 'system' && window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches) theme = 'dark';
    root.setAttribute('data-theme', theme);
    root.style.colorScheme = theme;
    // Accessibility settings (src/lib/shell/a11y.svelte.ts)
    var a = null;
    try { a = JSON.parse(get('neopbx_accessibility') || 'null'); } catch (e) { a = null; }
    if (!a || typeof a !== 'object') a = {};
    function applies(choice, query) {
        if (choice === 'on' || choice === 'off') return choice === 'on';
        try { return !!(window.matchMedia && window.matchMedia(query).matches); } catch (e) { return false; }
    }
    root.dataset.a11yReduceMotion = String(applies(a.reduceMotion, '(prefers-reduced-motion: reduce)'));
    root.dataset.a11yMoreContrast = String(applies(a.moreContrast, '(prefers-contrast: more)'));
    root.dataset.a11yUnderlineLinks = String(a.underlineLinks === true);
    root.dataset.a11yReadableFont = String(a.readableFont === true);
    // Sidebar width (same key and 200-320 px range as the shell), so the layout does not jump on load
    var sw = parseInt(get('neopbx_sidebar_width') || '', 10);
    if (sw > 0) root.style.setProperty('--sidebar-w', Math.min(320, Math.max(200, sw)) + 'px');
    window.__NEOPBX_BOOT__ = boot;
    // Start both requests now, before the app's modules load
    var opts = { credentials: 'same-origin', headers: { Accept: 'application/json' } };
    boot.strings = fetch(boot.strings_url, opts);
    // Pages outside the console (sign-in, setup, errors) have no session to ask for
    var path = location.pathname || '/';
    var isPublic = false;
    for (var i = 0; i < boot.public_paths.length; i++) { if (path === boot.public_paths[i] || path.indexOf(boot.public_paths[i] + '/') === 0) isPublic = true; }
    if (!isPublic) boot.session = fetch('/api/console/bootstrap', opts);
})
