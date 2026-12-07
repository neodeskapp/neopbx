//go:build !unix

package updater

import "os"

// giveFolderOwner does nothing where files have no Unix owner.
func giveFolderOwner(*os.File, string) error { return nil }
