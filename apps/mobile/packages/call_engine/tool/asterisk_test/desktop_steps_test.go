package main

import (
	"bytes"
	"image/png"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestDesktopShotRefusesNamesThatAreNoFileName(t *testing.T) {
	c := &controlServer{}
	for _, name := range []string{"", "../x", "a/b", "Shot", strings.Repeat("a", 65)} {
		rec := httptest.NewRecorder()
		c.desktopShot(rec, httptest.NewRequest(http.MethodPost, "/step/desktop-shot", strings.NewReader(`{"name":"`+name+`"}`)))
		if rec.Code != http.StatusBadRequest {
			t.Errorf("name %q: status %d, want 400", name, rec.Code)
		}
	}
}

func TestDesktopShotWithoutFolderTakesNoPicture(t *testing.T) {
	t.Setenv("CALL_ENGINE_SHOT_DIR", "")
	c := &controlServer{}
	rec := httptest.NewRecorder()
	c.desktopShot(rec, httptest.NewRequest(http.MethodPost, "/step/desktop-shot", strings.NewReader(`{"name":"desktop-call"}`)))
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), `"ok":true`) {
		t.Fatalf("got %d %s", rec.Code, rec.Body.String())
	}
}

func TestDrawnPictureIsASquarePNG(t *testing.T) {
	img, err := png.Decode(bytes.NewReader(drawnPicture()))
	if err != nil {
		t.Fatal(err)
	}
	if b := img.Bounds(); b.Dx() != 256 || b.Dy() != 256 {
		t.Fatalf("picture is %v", b)
	}
}
