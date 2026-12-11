package faxprinter

import (
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"os/user"
	"regexp"
	"strings"
	"time"
	"unicode/utf16"
)

// Windows puts the printer on Windows' own "Microsoft Print To PDF"
// driver, with no driver to download, writing each printout as a PDF into
// a file in the account's own folder (a local port named by that file),
// and lets only the account print to it (its security descriptor). The
// program takes the file and has Windows' own PDF renderer draw the pages
// (spool_windows.go).
//
// Windows' IPP class driver (Add-Printer -IppURL against the IPP printer
// of this program) was the first choice: Windows adds the printer and
// renders a printout, but its IPP port reads the printer's attributes and
// never sends the job, with nothing in the print logs (tried on the
// GitHub Windows runners, see docs/desktop-fax.md).
//
// Windows adds local printers only for administrators: the one action
// asks for elevation (UAC) once. PowerShell gets its scripts as an encoded
// command (reading a script from standard input it runs it line by line
// and leaves blocks of several lines unfinished).
type Windows struct {
	// Spool is the file the printer writes printouts to.
	Spool string
}

// PSQuote quotes a string for PowerShell.
func PSQuote(s string) string { return "'" + strings.ReplaceAll(s, "'", "''") + "'" }

var sidRE = regexp.MustCompile(`^S-1-[0-9-]+$`)

// PrinterSDDL is Windows' default security descriptor of a printer with
// Everyone (WD) replaced by the account: only it, the system and the
// administrators (who manage printers) may print to it. The account may
// also delete it (SD), so turning the printer off, signing out and
// uninstalling take it out without an administrator; it may not change it.
func PrinterSDDL(sid string) (string, error) {
	if !sidRE.MatchString(sid) {
		return "", errors.New("faxprinter: not a security identifier")
	}
	return "O:BAG:SYD:" +
		"(A;;LCSWSDRCWDWO;;;SY)(A;OIIO;RPWPSDRCWDWO;;;SY)" +
		"(A;;LCSWSDRCWDWO;;;BA)(A;OIIO;RPWPSDRCWDWO;;;BA)" +
		"(A;OIIO;GA;;;CO)(A;OIIO;GA;;;AC)" +
		"(A;;SWRCSD;;;" + sid + ")(A;CIIO;GX;;;" + sid + ")" +
		"(A;;SWRC;;;AC)(A;CIIO;GX;;;AC)", nil
}

// WindowsAddScript is the PowerShell that adds the printer; it prints OK, DENIED or FAILED and the reason.
func WindowsAddScript(name, spool string, r Registration) (string, error) {
	sddl, err := PrinterSDDL(r.SID)
	if err != nil {
		return "", err
	}
	return strings.Join([]string{
		"$ErrorActionPreference = 'Stop'",
		"$name = " + PSQuote(name),
		"$port = " + PSQuote(spool),
		"try {",
		"  $old = Get-Printer -Name $name -ErrorAction SilentlyContinue",
		// Only this account's own printer, the one writing into its folder, is replaced
		"  if ($old -and $old.PortName -ne $port) { throw ('another printer is named ' + $name) }",
		"  if ($old) { Remove-Printer -Name $name }",
		// Windows adds the port and printer only where the file's folder is; the spool takes it away again
		"  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $port) | Out-Null",
		"  if (-not (Get-PrinterPort -Name $port -ErrorAction SilentlyContinue)) { Add-PrinterPort -Name $port }",
		"  Add-Printer -Name $name -DriverName 'Microsoft Print To PDF' -PortName $port",
		"  Set-Printer -Name $name -PermissionSDDL " + PSQuote(sddl),
		"  Write-Output 'OK'",
		"} catch {",
		"  if ($_.Exception.HResult -eq -2147024891 -or $_.Exception.Message -match 'Access is denied|0x80070005|denied') { Write-Output 'DENIED' }",
		"  else { Write-Output ('FAILED ' + $_.Exception.Message) }",
		"}",
	}, "\n"), nil
}

func windowsRemoveScript(name, spool string) string {
	return strings.Join([]string{
		"$ErrorActionPreference = 'Stop'",
		"try {",
		"  $p = Get-Printer -Name " + PSQuote(name) + " -ErrorAction SilentlyContinue",
		"  if ($p) { Remove-Printer -Name " + PSQuote(name) + " }",
		"  if (Get-PrinterPort -Name " + PSQuote(spool) + " -ErrorAction SilentlyContinue) { Remove-PrinterPort -Name " + PSQuote(spool) + " }",
		"  Write-Output 'OK'",
		"} catch {",
		"  if ($_.Exception.Message -match 'Access is denied|0x80070005|denied') { Write-Output 'DENIED' } else { Write-Output ('FAILED ' + $_.Exception.Message) }",
		"}",
	}, "\n")
}

const windowsListScript = "$ErrorActionPreference = 'SilentlyContinue'\n" +
	"Get-Printer | Where-Object { $_.Name -like 'NeoPBX Fax*' } | ForEach-Object { [pscustomobject]@{ name = $_.Name; port = $_.PortName } | ConvertTo-Json -Compress }"

func powershell(script string, timeout time.Duration) (string, string, int) {
	return run("", timeout, "powershell.exe", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-EncodedCommand", encodedCommand(script))
}

type winPrinter struct{ Name, Port string }

func (Windows) list() []winPrinter {
	out, _, _ := powershell(windowsListScript, time.Minute)
	var rows []winPrinter
	for _, line := range strings.Split(out, "\n") {
		var v struct {
			Name string `json:"name"`
			Port string `json:"port"`
		}
		if json.Unmarshal([]byte(strings.TrimSpace(line)), &v) == nil && v.Name != "" {
			rows = append(rows, winPrinter{v.Name, v.Port})
		}
	}
	return rows
}

// mine finds the account's printer: the one whose port is the account's spool file.
func (w Windows) mine(rows []winPrinter, _ Registration) *winPrinter {
	for i := range rows {
		if strings.EqualFold(rows[i].Port, w.Spool) {
			return &rows[i]
		}
	}
	return nil
}

// Pick is "NeoPBX Fax", or "NeoPBX Fax (<account>)" when another account's printer has that name.
func (w Windows) Pick(r Registration) string {
	for _, p := range w.list() {
		if p.Name == PrinterName && !strings.EqualFold(p.Port, w.Spool) {
			return fmt.Sprintf("%s (%s)", PrinterName, r.User)
		}
	}
	return PrinterName
}

// Taken reports whether a printer of the account's printer's name writes elsewhere: another account's.
func (w Windows) Taken(r Registration) bool {
	for _, p := range w.list() {
		if p.Name == r.Queue && !strings.EqualFold(p.Port, w.Spool) {
			return true
		}
	}
	return false
}

// DisplayName is the account's printer's name, or the one it will get.
func (w Windows) DisplayName(r Registration) string {
	if r.Queue != "" {
		return r.Queue
	}
	rows := w.list()
	if p := w.mine(rows, r); p != nil {
		return p.Name
	}
	for _, p := range rows {
		if p.Name == PrinterName {
			return fmt.Sprintf("%s (%s)", PrinterName, r.User)
		}
	}
	return PrinterName
}

// State says whether the account's printer is there.
func (w Windows) State(r Registration) (string, error) {
	if w.mine(w.list(), r) != nil {
		return StateReady, nil
	}
	return StateMissing, nil
}

func readResult(out, errOut string, _ int) error {
	lines := strings.Split(strings.TrimSpace(out), "\n")
	last := strings.TrimSpace(lines[len(lines)-1])
	switch {
	case last == "OK":
		return nil
	case last == "DENIED":
		return ErrNeedsAdmin
	case last == "CANCELLED":
		return ErrCancelled
	}
	msg := strings.TrimSpace(strings.TrimPrefix(last, "FAILED "))
	if msg == "" {
		msg = strings.TrimSpace(errOut)
	}
	return fmt.Errorf("faxprinter: %s", msg)
}

// Add adds the printer with the account's rights.
func (w Windows) Add(r Registration) error {
	script, err := WindowsAddScript(w.DisplayName(r), w.Spool, r)
	if err != nil {
		return err
	}
	return readResult(powershell(script, 2*time.Minute))
}

func encodedCommand(script string) string {
	u := utf16.Encode([]rune(script))
	b := make([]byte, 2*len(u))
	for i, c := range u {
		b[2*i], b[2*i+1] = byte(c), byte(c>>8)
	}
	return base64.StdEncoding.EncodeToString(b)
}

// elevated runs a script that prints OK in a PowerShell that asks for elevation once.
func elevated(script string) error {
	script = strings.Replace(script, "Write-Output 'OK'", "Write-Output 'OK'; exit 0", 1) + "\nexit 1"
	outer := strings.Join([]string{
		"$ErrorActionPreference = 'Stop'",
		"try {",
		"  $p = Start-Process -FilePath powershell.exe -Verb RunAs -WindowStyle Hidden -Wait -PassThru -ArgumentList '-NoProfile','-NonInteractive','-ExecutionPolicy','Bypass','-EncodedCommand','" + encodedCommand(script) + "'",
		"  if ($p.ExitCode -eq 0) { Write-Output 'OK' } else { Write-Output ('FAILED the elevated step ended with ' + $p.ExitCode) }",
		"} catch {",
		"  if ($_.Exception.Message -match 'canceled|cancelled|1223') { Write-Output 'CANCELLED' } else { Write-Output ('FAILED ' + $_.Exception.Message) }",
		"}",
	}, "\n")
	return readResult(powershell(outer, 5*time.Minute))
}

// AddAsAdmin asks for elevation once and adds the printer in the elevated PowerShell.
func (w Windows) AddAsAdmin(r Registration) error {
	script, err := WindowsAddScript(w.DisplayName(r), w.Spool, r)
	if err != nil {
		return err
	}
	if err := elevated(script); err != nil {
		return err
	}
	if st, _ := w.State(r); st != StateReady {
		return errors.New("faxprinter: the printer did not appear")
	}
	return nil
}

// Remove deletes the account's printer with the account's right to delete
// it (PrinterSDDL). The port stays: only an administrator may delete ports,
// and the next set-up takes it again.
func (w Windows) Remove(r Registration) error {
	p := w.mine(w.list(), r)
	if p == nil {
		return nil
	}
	if err := deletePrinter(p.Name); err != nil {
		return err
	}
	if w.mine(w.list(), r) != nil {
		return errors.New("faxprinter: the printer is still there")
	}
	return nil
}

// RemoveAsAdmin asks for elevation once and removes the printer and its port.
func (w Windows) RemoveAsAdmin(r Registration) error {
	p := w.mine(w.list(), r)
	if p == nil {
		return nil
	}
	if err := elevated(windowsRemoveScript(p.Name, w.Spool)); err != nil {
		return err
	}
	if w.mine(w.list(), r) != nil {
		return errors.New("faxprinter: the printer is still there")
	}
	return nil
}

// WindowsSID is the account's security identifier: on Windows Go's user id is the SID.
func WindowsSID() string {
	u, err := user.Current()
	if err != nil || !sidRE.MatchString(u.Uid) {
		return ""
	}
	return u.Uid
}
