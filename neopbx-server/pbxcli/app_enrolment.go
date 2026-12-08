package pbxcli

import (
	"fmt"
	"net/url"
	"strings"

	"rsc.io/qr"
)

// showAppEnrolment prints the complete URI and, on a terminal, a QR code.
// The quiet zone and light background are needed on dark terminals too.
func showAppEnrolment(env *Env, body any) int {
	data, _ := unwrap(body).(map[string]any)
	link, _ := data["link"].(string)
	if !strings.HasPrefix(link, "neopbx://enrol#") || visibleText(link) != link || strings.ContainsAny(link, "\n\r\t") {
		fmt.Fprintln(env.Stderr, "neopbx: invalid phone app setup link")
		return ExitFailed
	}
	fmt.Fprintln(env.Stdout, link)
	return drawLink(env, link)
}

// showAppInvitation prints an invitation's link with its end and, on a
// terminal, its QR code, which the phone app's scanner reads.
func showAppInvitation(env *Env, body any) int {
	data, _ := unwrap(body).(map[string]any)
	link, _ := data["link"].(string)
	u, err := url.Parse(link)
	if err != nil || u.Scheme != "https" && u.Scheme != "http" || u.Path != "/invite" || u.Fragment == "" ||
		visibleText(link) != link || strings.ContainsAny(link, "\n\r\t") {
		fmt.Fprintln(env.Stderr, "neopbx: invalid phone app invitation")
		return ExitFailed
	}
	fmt.Fprintln(env.Stdout, link)
	if inv, ok := data["invitation"].(map[string]any); ok {
		if end, ok := inv["expires_at"].(string); ok {
			fmt.Fprintln(env.Stdout, "Works once, until "+visibleText(end))
		}
	}
	if queued, _ := data["mail_queued"].(bool); queued {
		fmt.Fprintln(env.Stdout, "The link also went to the account's address.")
	}
	return drawLink(env, link)
}

// drawLink draws a link as a QR code when the output is a terminal.
func drawLink(env *Env, link string) int {
	if !env.isTerminal(env.Stdout) {
		return ExitOK
	}
	code, err := qr.Encode(link, qr.M)
	if err != nil {
		fmt.Fprintln(env.Stderr, "neopbx: cannot draw the phone app setup QR code")
		return ExitFailed
	}
	const quiet = 4
	for y := -quiet; y < code.Size+quiet; y += 2 {
		var line strings.Builder
		line.WriteString("\x1b[30;107m")
		for x := -quiet; x < code.Size+quiet; x++ {
			upper, lower := code.Black(x, y), code.Black(x, y+1)
			switch {
			case upper && lower:
				line.WriteRune('█')
			case upper:
				line.WriteRune('▀')
			case lower:
				line.WriteRune('▄')
			default:
				line.WriteByte(' ')
			}
		}
		line.WriteString("\x1b[0m\n")
		fmt.Fprint(env.Stdout, line.String())
	}
	return ExitOK
}
