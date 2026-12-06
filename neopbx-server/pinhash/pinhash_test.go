package pinhash

import (
	"errors"
	"testing"
)

func TestAPINMatchesOnlyItsOwnScopeAndServer(t *testing.T) {
	h, err := New("0123456789abcdef-secret")
	if err != nil {
		t.Fatal(err)
	}
	stored := h.Hash("room:1", "4711")
	if !h.Match("room:1", "4711", stored) {
		t.Fatal("the PIN does not match its own hash")
	}
	if h.Match("room:1", "4712", stored) || h.Match("room:2", "4711", stored) || h.Match("room:1", "4711", "") {
		t.Fatal("a wrong PIN, scope or an empty hash matched")
	}
	other, _ := New("another-secret-of-this-length")
	if other.Match("room:1", "4711", stored) {
		t.Fatal("another server's key matched")
	}
	if stored == "4711" || len(stored) != 67 {
		t.Errorf("stored form %q", stored)
	}
	if _, err := New("short"); err == nil {
		t.Error("a short secret was taken")
	}
}

func TestSimpleAndMalformedPINsAreRefused(t *testing.T) {
	for _, pin := range []string{"4711", "8264", "159357", "000100"} {
		if err := Check(pin); err != nil {
			t.Errorf("%s refused: %v", pin, err)
		}
	}
	for pin, want := range map[string]error{
		"123": ErrInvalid, "12a4": ErrInvalid, "1234567890123": ErrInvalid, "": ErrInvalid,
		"1111": ErrSimple, "1234": ErrSimple, "9876": ErrSimple, "8901": ErrSimple, "2109": ErrSimple,
	} {
		if err := Check(pin); !errors.Is(err, want) {
			t.Errorf("%q: %v, want %v", pin, err, want)
		}
	}
}
