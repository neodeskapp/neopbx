//go:build !unix

package realnet

import (
	"errors"
	"os"
)

func lockFile(*os.File) error { return errors.New("realnet: the real-network test runs on Linux") }

func ownedByMe(os.FileInfo) error { return nil }
