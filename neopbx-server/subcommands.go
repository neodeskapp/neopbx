package main

import (
	"context"
	"flag"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/envfile"
)

// subcommand is a command of neopbx-server besides running the server.
// run takes the arguments after the command's name and returns the exit
// status.
type subcommand struct {
	usage string
	run   func(args []string, stdout, stderr io.Writer) int
}

// subcommands are the commands a first argument that does not start with
// "-" names. Add a command here.
var subcommands map[string]subcommand

func init() {
	subcommands = map[string]subcommand{
		"version": {
			usage: "version                      print the version",
			run: func(args []string, stdout, stderr io.Writer) int {
				fmt.Fprintln(stdout, versionLine())
				return exitOK
			},
		},
		"help": {
			usage: "help                         list the commands",
			run: func(args []string, stdout, stderr io.Writer) int {
				usage(stdout)
				return exitOK
			},
		},
		"migrate": {
			usage: "migrate [--status]           bring the database to this release, or list its migrations",
			run:   runMigrate,
		},
		"config": {
			usage: "config check                 check the settings and name every value that does not read",
			run:   runConfig,
		},
		"env": {
			usage: "env template | env add-missing FILE   print the env file template, or add new settings to FILE",
			run:   runEnv,
		},
		"cli": cliSubcommand(),
	}
}

// runSubcommand runs the command args[0] names.
func runSubcommand(args []string, stdout, stderr io.Writer) int {
	cmd, ok := subcommands[args[0]]
	if !ok {
		fmt.Fprintf(stderr, "neopbx-server: unknown command %q\n\n", args[0])
		usage(stderr)
		return exitUsage
	}
	return cmd.run(args[1:], stdout, stderr)
}

func usage(w io.Writer) {
	fmt.Fprintln(w, "usage: neopbx-server [flags]        run the server")
	fmt.Fprintln(w, "       neopbx-server <command>")
	fmt.Fprintln(w)
	fmt.Fprintln(w, "Commands:")
	names := make([]string, 0, len(subcommands))
	for name := range subcommands {
		names = append(names, name)
	}
	sort.Strings(names)
	for _, name := range names {
		fmt.Fprintf(w, "  neopbx-server %s\n", subcommands[name].usage)
	}
	fmt.Fprintln(w)
	fmt.Fprintln(w, "Flags of the server (they win over the NEOPBX_ variables):")
	fs, _ := serveFlags(io.Discard)
	fs.SetOutput(w)
	fs.PrintDefaults()
}

// openStore opens the database the environment names, with its folder.
func openStore(ctx context.Context, cfg *config.Config) (*store.DB, error) {
	if !cfg.Database.Postgres {
		dir := cfg.DataDir
		if cfg.Database.DSN != "" {
			dir = filepath.Dir(cfg.Database.DSN)
		}
		if err := os.MkdirAll(dir, 0o750); err != nil {
			return nil, fmt.Errorf("make the data folder: %w", err)
		}
	}
	return store.Open(ctx, cfg.Database, cfg.DatabasePath)
}

// runMigrate is "migrate": apply the migrations this binary has, or with
// --status list what the database has.
func runMigrate(args []string, stdout, stderr io.Writer) int {
	fs := flag.NewFlagSet("migrate", flag.ContinueOnError)
	fs.SetOutput(stderr)
	status := fs.Bool("status", false, "list the migrations and stop")
	if err := fs.Parse(args); err != nil || fs.NArg() > 0 {
		fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["migrate"].usage)
		return exitUsage
	}
	cfg, err := config.Load(os.Getenv, nil)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Minute)
	defer cancel()
	db, err := openStore(ctx, cfg)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	defer db.Close()
	if *status {
		all, err := store.Migrations(db.Dialect())
		if err != nil {
			fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
			return exitFailed
		}
		applied, err := db.AppliedMigrations(ctx)
		if err != nil {
			fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
			return exitFailed
		}
		at := map[int]store.Applied{}
		for _, a := range applied {
			at[a.Version] = a
		}
		for _, m := range all {
			state := "pending"
			if a, ok := at[m.Version]; ok {
				state = "applied " + a.AppliedAt.UTC().Format("2006-01-02T15:04:05.000Z")
			}
			fmt.Fprintf(stdout, "%04d_%s  %s\n", m.Version, m.Name, state)
		}
		return exitOK
	}
	res, err := db.Migrate(ctx)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	fmt.Fprintf(stdout, "The database is at migration %04d (%d applied now, %s).\n", res.To, len(res.Applied), db.Dialect())
	return exitOK
}

// runConfig is "config check".
func runConfig(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 || args[0] != "check" {
		fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["config"].usage)
		return exitUsage
	}
	cfg, err := config.Load(os.Getenv, nil)
	if err != nil {
		for _, line := range strings.Split(err.Error(), "\n") {
			fmt.Fprintln(stderr, "neopbx-server: "+line)
		}
		return exitFailed
	}
	if err := checkPorts(startListeners(cfg)); err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	db := "SQLite file " + cfg.DatabasePath
	switch {
	case cfg.Database.Postgres:
		db = "PostgreSQL"
	case cfg.Database.DSN != "":
		db = "SQLite file " + cfg.Database.DSN
	}
	fmt.Fprintf(stdout, "The settings read. The server would listen on %s, keep its data in %s and use the %s.\n", cfg.Addr(), cfg.DataDir, db)
	return exitOK
}

// runEnv is "env template" and "env add-missing FILE".
func runEnv(args []string, stdout, stderr io.Writer) int {
	switch {
	case len(args) == 1 && args[0] == "template":
		fmt.Fprintln(stdout, "# NeoPBX settings. Remove the # in front of a line to change its value.")
		for _, e := range config.Template() {
			fmt.Fprintln(stdout)
			for _, about := range e.About {
				fmt.Fprintln(stdout, "# "+about)
			}
			fmt.Fprintf(stdout, "# %s=%s\n", e.Key, e.Default)
		}
		return exitOK
	case len(args) == 2 && args[0] == "add-missing":
		added, err := envfile.AddMissingToFile(args[1], config.Template())
		if err != nil {
			fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
			return exitFailed
		}
		fmt.Fprintf(stdout, "Added %d settings to %s.\n", len(added), args[1])
		return exitOK
	}
	fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["env"].usage)
	return exitUsage
}
