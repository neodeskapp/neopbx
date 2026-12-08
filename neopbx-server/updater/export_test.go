package updater

import (
	"testing"
	"time"
)

// SetAPITimeout shortens apiTimeout for one test.
func SetAPITimeout(t testing.TB, d time.Duration) {
	old := apiTimeout
	apiTimeout = d
	t.Cleanup(func() { apiTimeout = old })
}

// SetBundleFileLimit lowers the size a bundle's file may have for one test.
func SetBundleFileLimit(t testing.TB, n int64) {
	old := bundleFileLimit
	bundleFileLimit = n
	t.Cleanup(func() { bundleFileLimit = old })
}
