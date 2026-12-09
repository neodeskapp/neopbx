package widget

import "strings"

// BrowserName is the short form of a browser's User-Agent that the store
// keeps of a visitor: the browser and the system ("Firefox, Windows"),
// or "" when neither is known. The full string is never kept (#1032). A
// value that already is a short form is answered as it is.
func BrowserName(ua string) string {
	if !strings.Contains(ua, "/") {
		return cut(oneLine(ua), 40)
	}
	has := func(s string) bool { return strings.Contains(ua, s) }
	browser := ""
	switch {
	case has("Edg/"):
		browser = "Edge"
	case has("OPR/"):
		browser = "Opera"
	case has("Firefox/"):
		browser = "Firefox"
	case has("Chrome/"):
		browser = "Chrome"
	case has("Safari/"):
		browser = "Safari"
	}
	system := ""
	switch {
	case has("Android"):
		system = "Android"
	case has("iPhone"), has("iPad"):
		system = "iOS"
	case has("Windows"):
		system = "Windows"
	case has("Mac OS X"):
		system = "macOS"
	case has("Linux"):
		system = "Linux"
	}
	switch {
	case browser != "" && system != "":
		return browser + ", " + system
	case browser != "":
		return browser
	}
	return system
}
