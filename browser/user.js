// Shared prefs for Firefox and LibreWolf.
// Linked into every profile by browser/link-user-js.sh.
// Read at browser start and overrides changes made in the UI,
// so to change a pref permanently: edit it here, then restart the browser.

// --- Scrolling and mouse ---
user_pref("general.autoScroll", true);                       // middle-click autoscroll
user_pref("middlemouse.paste", false);                       // no paste on middle-click
user_pref("general.smoothScroll.lines.durationMaxMS", 100);
user_pref("general.smoothScroll.lines.durationMinMS", 100);
user_pref("widget.gtk.overlay-scrollbars.enabled", false);   // always show scrollbars
user_pref("toolkit.scrollbox.verticalScrollDistance", 10);   // arrow up/down: 10 lines (default 3)

// --- Full screen: keep tabs and toolbar visible ---
user_pref("browser.fullscreen.autohide", false);

// --- Look ---
user_pref("ui.systemUsesDarkTheme", 1);
user_pref("browser.theme.content-theme", 0);                 // 0 = dark
user_pref("browser.theme.toolbar-theme", 0);
user_pref("browser.uidensity", 0);
user_pref("browser.touchmode.auto", false);
user_pref("browser.toolbars.bookmarks.visibility", "always");

// --- New tab and tabs ---
user_pref("browser.newtabpage.enabled", false);              // blank new tab
user_pref("browser.tabs.groups.smart.userEnabled", false);
