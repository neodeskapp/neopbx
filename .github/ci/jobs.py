#!/usr/bin/env python3
"""Which jobs of ci.yml a pull request runs, from the files it changes.

A job runs when a changed file matches one of its patterns, or when a
changed file is shared (SHARED) or known to no rule at all: then every job
runs. A push to main (a merge) runs ON_MAIN; the nightly run and a run by
hand run every job. "CI passed" fails when a job this script names did not
succeed (.github/ci/passed.py), so a skipped job can only be one no rule
asked for.

A pattern is a path; "/**" at its end takes everything under it.

  jobs.py [--event <name>] < changed-files     one job id per line
  jobs.py --table                              the table in ci.yml's head
"""

import argparse
import fnmatch
import sys

# Every job runs when one of these changes: the workflows and their tools,
# the test stack, the images and the files every part is made from.
SHARED = [
    ".github/**",
    "docker/**",
    "design/**",
    "neopbx-server/openapi/openapi.json",
    "neopbx-server/pbxcli/commands.json",
    "neopbx-server/console/static/files/lang/**",
    "neopbx-server/go.mod",
    "neopbx-server/go.sum",
    "VERSION",
    ".node-version",
    ".gitattributes",
    ".gitignore",
]

# A merge to main runs these: what breaks when two pull requests that passed
# alone meet (a route or a setting next to another one, a name both use, a
# generated file), in a few runners. The nightly run runs the rest.
ON_MAIN = ["checks", "go", "web", "contract"]

# The paths of files no test reads: they run the repo checks alone.
DOCS_ONLY = [
    "README.md",
    "CHANGELOG.md",
    "CONTRIBUTING.md",
    "TRADEMARKS.md",
    "NOTICE.md",
    "LICENSE",
    "THIRD_PARTY_NOTICES.md",
]

SERVER = "neopbx-server/**"
WEB = "web-ui/**"
DOCS = "docs/**"
INSTALL = "install/**"
APP = "apps/mobile/**"
# A name that starts with "@" stands for a group of patterns
GROUPS = {
    # Where the phone app's sign-in is served and checked: its own routes
    # (/api/app/sign-in, app sessions) and the browser's it shares
    # (/api/auth). The emulator test in "mobile" signs in through them.
    "@sign-in": [
        "neopbx-server/auth/**",
        "neopbx-server/console/authn/**",
        "neopbx-server/console/appsession/**",
        "neopbx-server/console/session/**",
        "neopbx-server/console/identity/**",
        "neopbx-server/console/passkeys/**",
        "neopbx-server/console/passwordlinks/**",
        "neopbx-server/console/allowfrom/**",
        "neopbx-server/console/routes/appsignin/**",
        "neopbx-server/console/routes/signin/**",
        "neopbx-server/console/routes/identity/**",
    ],
    "@vm-image": [
        "neopbx-server/updater/**",
        "neopbx-server/cmd/releasesign/**",
        "neopbx-server/subcommands_appliance.go",
        "neopbx-server/subcommands_update.go",
        "neopbx-server/console/routes/sysadmin/updates.go",
    ],
    "@calls": [
        "neopbx-server/calling/**",
        "neopbx-server/engine/**",
        "neopbx-server/console/sipws/**",
        "neopbx-server/console/handlers/**",
        "neopbx-server/asterisk/astconf/**",
        "neopbx-server/phonefarm/**",
    ],
}

# The job ids of ci.yml and what runs them. "checks" runs for every change.
# A job whose list starts with "!" runs for its own paths alone, not for
# shared files: the VM image (15 minutes with KVM) is built by a pull
# request that changes what it is made of, and every night.
JOBS = {
    "checks": ["**"],
    "go": [SERVER, WEB, DOCS, INSTALL],
    "go-foundation": [SERVER, WEB, DOCS],
    "asterisk": [],
    "web": [WEB],
    "calls": [SERVER],
    "browser-calls": [SERVER, WEB],
    "e2e": [SERVER, WEB],
    "install": [SERVER, WEB, INSTALL],
    "contract": [SERVER],
    "native-install": [SERVER, WEB, INSTALL],
    "vm-image": ["!", "appliance/**", INSTALL, "@vm-image", ".github/workflows/vm-image.yml"],
    "helm": [SERVER, WEB, "deploy/**"],
    "meetings": [SERVER, WEB],
    "apps": [SERVER, WEB, "apps/desktop/**", "apps/browser-extension/**"],
    "sbc": [SERVER, INSTALL],
    "mobile-call-engine": ["apps/mobile/packages/call_engine/**", "@calls"],
    "mobile-car-android": ["apps/mobile/packages/car/**"],
    "mobile-car-ios": ["apps/mobile/packages/car/**"],
    "desktop-calls": [SERVER, WEB, "apps/desktop/**"],
    # The fax printer: the desktop app, its printer program and the server's
    # fax code and routes it sends through (the apps job runs its Linux part)
    "desktop-fax": [
        "apps/desktop/**",
        "neopbx-server/faxprinter/**",
        "neopbx-server/cmd/neopbx-fax-printer/**",
        "neopbx-server/fax/**",
        "neopbx-server/console/routes/fax/**",
    ],
    "mobile-telecom-android": ["apps/mobile/packages/telecom/**"],
    "mobile-telecom-ios": ["apps/mobile/packages/telecom/**"],
    "mobile": [APP, "neopbx-server/console/contract/testdata/golden/cases/**", "@sign-in"],
    "mobile-calling-android": [APP, "@calls"],
    # The desktop app is the phone app on Windows, macOS and Linux: its calls
    # on Linux go through the server's calling stack like the emulator's.
    "desktop-app": [APP, "@calls"],
    "mobile-car-e2e-android": [APP, "@calls"],
    "mobile-push-android": [
        APP,
        "relay/**",
        "neopbx-server/mobilepush/**",
        "neopbx-server/notifications/**",
        "neopbx-server/console/routes/mobilepush/**",
        "@calls",
    ],
}

# The areas every path of the repository falls in; a path in none of them
# is unknown and runs everything.
def patterns(job):
    out = []
    for p in JOBS[job]:
        if p != "!":
            out += GROUPS.get(p, [p])
    return out


def own_paths_only(job):
    return JOBS[job][:1] == ["!"]


KNOWN = sorted({p for j in JOBS for p in patterns(j) if p != "**"} | set(SHARED) | set(DOCS_ONLY))


def matches(path, pattern):
    if pattern.endswith("/**"):
        return path.startswith(pattern[:-2])
    return fnmatch.fnmatchcase(path, pattern)


def jobs_for(files, event="pull_request"):
    files = [f.strip() for f in files if f.strip()]
    if event == "push":
        return list(ON_MAIN)
    if event != "pull_request" or not files:
        return list(JOBS)
    everything = any(
        any(matches(f, p) for p in SHARED) or not any(matches(f, p) for p in KNOWN) for f in files
    )
    return [
        j
        for j in JOBS
        if (everything and not own_paths_only(j)) or any(matches(f, p) for f in files for p in patterns(j))
    ]


def _names(ps):
    return [p[:-3] if p.endswith("/**") else p for p in ps]


def _rows(label, width, words):
    """label, then the words joined by commas, wrapped at 78 columns."""
    rows, line = [], ""
    for i, w in enumerate(words):
        w += "," if i < len(words) - 1 else ""
        if line and len("#   %-*s  %s %s" % (width, "", line, w)) > 78:
            rows.append(line)
            line = w
        else:
            line = (line + " " + w).strip()
    rows.append(line)
    return ["#   %-*s  %s" % (width, label if i == 0 else "", r) for i, r in enumerate(rows)]


def table():
    """The lines of the table in ci.yml's head comment."""
    width = max(len(j) for j in JOBS)
    out = ["#   %-*s  %s" % (width, "job", "runs for changes under")]
    for job, ps in JOBS.items():
        words = ["every change"] if ps == ["**"] else (_names([p for p in ps if p != "!"]) or ["shared files only"])
        if ps[:1] == ["!"]:
            words.append("(not for shared files)")
        out += _rows(job, width, words)
    out.append("#")
    for name, ps in GROUPS.items():
        out += _rows(name, width, _names(ps))
    out.append("#")
    out.append("#   These run every job but the ones marked, and so does any path no")
    out.append("#   rule names:")
    out += _rows("", width, _names(SHARED))
    out.append("#   These run the repo checks alone:")
    out += _rows("", width, DOCS_ONLY)
    out.append("#   A merge to main runs:")
    out += _rows("", width, ON_MAIN)
    return out


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("--event", default="pull_request")
    ap.add_argument("--table", action="store_true")
    args = ap.parse_args(argv)
    if args.table:
        print("\n".join(table()))
        return 0
    for job in jobs_for(sys.stdin.read().splitlines(), args.event):
        print(job)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
