package faxprinter

import (
	"bytes"
	"errors"
	"fmt"
	"image/png"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"time"
)

// Spool takes the printouts the Windows printer writes into the account's
// spool file (windows.go): each one is moved away from the spooler as soon
// as the spooler lets go of it, drawn into pages by Windows' own PDF
// renderer and handed to the jobs like a printout over IPP. The PDF and
// the drawn pages live only in the account's own folder and only until
// the pages are read.
type Spool struct {
	// File is where the printer writes; Dir holds the files while they are drawn.
	File, Dir string
	Jobs      *Jobs
	// Render draws a PDF's pages as PNG files into a folder and returns them in order.
	Render func(pdf, out string) ([]string, error)
	Log    func(string)
}

// SpoolDPI is the resolution the pages are drawn at: enough for the fax's 204 dpi.
const SpoolDPI = 200

// ErrSpoolTooManyPages is a PDF with more pages than a printout may have.
var ErrSpoolTooManyPages = errors.New("faxprinter: too many pages")

// Run looks for printouts until stop closes.
func (s *Spool) Run(stop <-chan struct{}) {
	// What a program that ended while drawing left behind goes at start
	_ = os.RemoveAll(s.Dir)
	_ = os.MkdirAll(s.Dir, 0o700)
	seq := 0
	t := time.NewTicker(700 * time.Millisecond)
	defer t.Stop()
	for {
		select {
		case <-stop:
			return
		case <-t.C:
		}
		if _, err := os.Stat(s.File); err != nil {
			continue
		}
		seq++
		taken := filepath.Join(s.Dir, fmt.Sprintf("printout-%d-%d.pdf", time.Now().UnixNano(), seq))
		// The spooler holds the file while it writes; the move works once it is done
		if err := os.Rename(s.File, taken); err != nil {
			continue
		}
		go s.take(taken)
	}
}

func (s *Spool) log(format string, a ...any) {
	if s.Log != nil {
		s.Log(fmt.Sprintf(format, a...))
	}
}

func (s *Spool) take(pdf string) {
	defer os.Remove(pdf)
	out := strings.TrimSuffix(pdf, ".pdf")
	if err := os.MkdirAll(out, 0o700); err != nil {
		s.log("spool: %v", err)
		return
	}
	defer os.RemoveAll(out)
	files, err := s.Render(pdf, out)
	if errors.Is(err, ErrSpoolTooManyPages) {
		s.Jobs.emit(Event{Type: "refused", Reason: "too_many_pages", Max: MaxPages})
		return
	}
	if err != nil || len(files) == 0 {
		s.log("spool: the PDF was not drawn: %v", err)
		s.Jobs.emit(Event{Type: "refused", Reason: "unreadable"})
		return
	}
	p, err := printoutOf("", func(each func(GrayPage) error) error {
		for _, f := range files {
			b, err := os.ReadFile(f)
			if err != nil {
				return err
			}
			img, err := png.Decode(bytes.NewReader(b))
			if err != nil {
				return fmt.Errorf("%w: %v", ErrRaster, err)
			}
			if err := each(GrayPage{grayOfImage(img), SpoolDPI, SpoolDPI}); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		s.log("spool: %v", err)
		s.Jobs.emit(Event{Type: "refused", Reason: "unreadable"})
		return
	}
	// The files go before the app hears of the printout
	_ = os.RemoveAll(out)
	_ = os.Remove(pdf)
	s.Jobs.put(p)
}

// WindowsRenderScript draws a PDF's pages as PNG files with Windows' own
// PDF renderer (Windows.Data.Pdf, in every Windows 10 and 11) at SpoolDPI;
// it prints PAGES and their number, TOOMANY, or FAILED and the reason.
func WindowsRenderScript(pdf, out string, maxPages int) string {
	return strings.Join([]string{
		"$ErrorActionPreference = 'Stop'",
		"try {",
		"  Add-Type -AssemblyName System.Runtime.WindowsRuntime",
		"  $ext = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }",
		"  $op = $ext | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1",
		"  $act = $ext | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' } | Select-Object -First 1",
		"  function Await($o, [Type]$t) { $task = $op.MakeGenericMethod($t).Invoke($null, @($o)); $task.Wait() | Out-Null; $task.Result }",
		"  function Done($a) { $act.Invoke($null, @($a)).Wait() | Out-Null }",
		"  [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime] | Out-Null",
		"  [Windows.Storage.StorageFolder, Windows.Storage, ContentType = WindowsRuntime] | Out-Null",
		"  [Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType = WindowsRuntime] | Out-Null",
		"  [Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null",
		"  $file = Await ([Windows.Storage.StorageFile]::GetFileFromPathAsync(" + PSQuote(pdf) + ")) ([Windows.Storage.StorageFile])",
		"  $doc = Await ([Windows.Data.Pdf.PdfDocument]::LoadFromFileAsync($file)) ([Windows.Data.Pdf.PdfDocument])",
		"  if ($doc.PageCount -gt " + strconv.Itoa(maxPages) + ") { Write-Output 'TOOMANY'; exit 0 }",
		"  $folder = Await ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync(" + PSQuote(out) + ")) ([Windows.Storage.StorageFolder])",
		"  for ($i = 0; $i -lt $doc.PageCount; $i++) {",
		"    $page = $doc.GetPage($i)",
		"    $opts = New-Object Windows.Data.Pdf.PdfPageRenderOptions",
		"    $opts.DestinationWidth = [uint32][math]::Round($page.Size.Width / 96 * " + strconv.Itoa(SpoolDPI) + ")",
		"    $opts.DestinationHeight = [uint32][math]::Round($page.Size.Height / 96 * " + strconv.Itoa(SpoolDPI) + ")",
		"    $f = Await ($folder.CreateFileAsync(('page-{0:d4}.png' -f $i), [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])",
		"    $stream = Await ($f.OpenAsync([Windows.Storage.FileAccessMode]::ReadWrite)) ([Windows.Storage.Streams.IRandomAccessStream])",
		"    Done ($page.RenderToStreamAsync($stream, $opts))",
		"    $stream.Dispose()",
		"    $page.Dispose()",
		"  }",
		"  Write-Output ('PAGES ' + $doc.PageCount)",
		"} catch { Write-Output ('FAILED ' + $_.Exception.Message) }",
	}, "\n")
}

// RenderWithWindows draws a PDF's pages with Windows' own PDF renderer.
func RenderWithWindows(pdf, out string) ([]string, error) {
	stdout, errOut, _ := powershell(WindowsRenderScript(pdf, out, MaxPages), 5*time.Minute)
	lines := strings.Split(strings.TrimSpace(stdout), "\n")
	last := strings.TrimSpace(lines[len(lines)-1])
	switch {
	case last == "TOOMANY":
		return nil, ErrSpoolTooManyPages
	case !strings.HasPrefix(last, "PAGES "):
		return nil, fmt.Errorf("faxprinter: %s %s", strings.TrimPrefix(last, "FAILED "), strings.TrimSpace(errOut))
	}
	files, _ := filepath.Glob(filepath.Join(out, "page-*.png"))
	sort.Strings(files)
	if n, _ := strconv.Atoi(strings.TrimPrefix(last, "PAGES ")); n != len(files) {
		return nil, fmt.Errorf("faxprinter: %d pages drawn of %d", len(files), n)
	}
	return files, nil
}

var spoolNameRE = regexp.MustCompile(`[^A-Za-z0-9._-]`)

// SpoolFile is the file the Windows printer of a folder writes to.
func SpoolFile(dir string) string {
	return filepath.Join(dir, "spool", spoolNameRE.ReplaceAllString("printout.pdf", "_"))
}
