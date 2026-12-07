package pbxcli

import (
	"fmt"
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
