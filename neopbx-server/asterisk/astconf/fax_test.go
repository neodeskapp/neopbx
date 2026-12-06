package astconf

import (
	"strings"
	"testing"
)

func TestFaxHelpersOnlyWithFax(t *testing.T) {
	cfg := sampleConfig()
	cfg.Fax.Enabled = false
	files, err := Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	ext := string(files[FileExtensions])
	for _, name := range []string{FaxReceiveContext, FaxSendContext, FaxResultContext, "exten => fax,"} {
		if strings.Contains(ext, name) {
			t.Errorf("without fax the dialplan has %q", name)
		}
	}
	cfg.Fax.Enabled = true
	files, err = Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	ext = string(files[FileExtensions])
	trunks := ext[strings.Index(ext, "["+TrunkContext+"]"):]
	trunks = trunks[:strings.Index(trunks, "\n\n")]
	if !strings.Contains(trunks, "exten => fax,1,Stasis(neopbx,fax-detected)") {
		t.Errorf("the trunks' context has no fax extension:\n%s", trunks)
	}
	for _, line := range []string{
		"ReceiveFAX(${NPBX_FAX_FILE},${NPBX_FAX_OPTIONS})",
		"SendFAX(${NPBX_FAX_FILE},${NPBX_FAX_OPTIONS})",
		"Set(CHANNEL(hangup_handler_push)=neopbx-fax-result,s,1)",
		"Stasis(neopbx,fax-done)",
		"Set(NPBX_FAX_PAGES=${FAXOPT(pages)})",
	} {
		if !strings.Contains(ext, line) {
			t.Errorf("the dialplan lacks %q", line)
		}
	}
}

func TestFaxNeedsItsModules(t *testing.T) {
	cfg := sampleConfig()
	var kept []string
	for _, m := range cfg.Modules {
		if m != "res_fax_spandsp" {
			kept = append(kept, m)
		}
	}
	cfg.Modules = kept
	if err := Validate(cfg); err == nil || !strings.Contains(err.Error(), "res_fax_spandsp") {
		t.Fatalf("a config with fax but without res_fax_spandsp: %v", err)
	}
}

func TestATrunkContactCannotBeTheFaxExtension(t *testing.T) {
	cfg := sampleConfig()
	for i := range cfg.Trunks {
		if cfg.Trunks[i].ID == "t1" {
			cfg.Trunks[i].ContactUser = "fax"
		}
	}
	if err := Validate(cfg); err == nil || !strings.Contains(err.Error(), "contact_user") {
		t.Fatalf("contact user fax with fax on: %v", err)
	}
	cfg.Fax.Enabled = false
	if err := Validate(cfg); err != nil {
		t.Fatalf("contact user fax with fax off: %v", err)
	}
}
