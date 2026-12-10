#!/usr/bin/env python3
"""Fails when a job of a workflow runs Gradle without the Gradle action
(.github/actions/gradle) in a step before it, or sets Gradle up another way.

A job runs Gradle when a step's run or script names gradlew, builds an
Android app with Flutter (flutter build apk or appbundle, flutter drive) or
starts one of the phone app's emulator scripts (apps/mobile/tool/ci_android_*),
which build an APK. Another way is gradle/actions/setup-gradle or
actions/setup-java with "cache: gradle": their caches and retries differ.

Run from the repository's root: python3 -I .github/actions/gradle/check.py
"""

import glob
import re
import sys

ACTION = "./.github/actions/gradle"
RUNS_GRADLE = re.compile(
    r"gradlew|flutter\s+build\s+(apk|appbundle)|flutter\s+drive"
    r"|\b(ba)?sh\s+\S*ci_android_[a-z_]+\.sh"
)
OTHER_WAY = re.compile(r"gradle/actions/setup-gradle|^\s*cache:\s*gradle\s*$")
USES_ACTION = re.compile(r"^\s*(-\s+)?uses:\s*" + re.escape(ACTION) + r"\s*(#.*)?$")


def jobs(text):
    """Yields (job id, first line number, lines) for each job of a workflow."""
    lines = text.split("\n")
    in_jobs = False
    job, start, body = None, 0, []
    for n, line in enumerate(lines, 1):
        if not in_jobs:
            if line.rstrip() == "jobs:":
                in_jobs = True
            continue
        if line and not line.startswith(" ") and not line.startswith("#"):
            break
        m = re.match(r"^  ([A-Za-z0-9_-]+):\s*(#.*)?$", line)
        if m:
            if job:
                yield job, start, body
            job, start, body = m.group(1), n, []
            continue
        if job:
            body.append((n, line))
    if job:
        yield job, start, body


def problems_of(path, text):
    out = []
    for job, _, body in jobs(text):
        action_at = None
        for n, line in body:
            code = line.split("#", 1)[0] if line.lstrip().startswith("#") else line
            if not code.strip():
                continue
            if OTHER_WAY.search(code):
                out.append(
                    "%s:%d: job %s sets Gradle up without %s" % (path, n, job, ACTION)
                )
            if action_at is None and USES_ACTION.match(code):
                action_at = n
            if RUNS_GRADLE.search(code) and action_at is None:
                out.append(
                    "%s:%d: job %s runs Gradle without %s in a step before it"
                    % (path, n, job, ACTION)
                )
                break
    return out


def main(paths):
    problems = []
    for path in paths:
        with open(path, encoding="utf-8") as f:
            problems += problems_of(path, f.read())
    for p in problems:
        print(p)
    if problems:
        print(
            "Every job that runs Gradle sets it up with %s (see its action.yml)." % ACTION
        )
        return 1
    print("Every job that runs Gradle sets it up with %s." % ACTION)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:] or sorted(glob.glob(".github/workflows/*.yml"))))
