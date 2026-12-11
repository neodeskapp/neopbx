# Flaky tests

A test is flaky when it fails and passes on the same commit. Every pull request runs about forty
checks, and one flaky test costs a rerun of twenty minutes and teaches everyone to rerun red
instead of reading it. So a flaky test is a bug, and it gets an issue and a fix like any other.

## Finding them

```sh
.github/flaky.sh        # the last 7 days of the CI workflow
.github/flaky.sh 3      # the last 3 days
```

The script lists every test that failed in a run whose commit went green later, with how often
it failed and the address of a failed job. It reads the runs, the jobs of the attempts that
failed and those jobs' logs through `gh`, and keeps what it fetched in
`$TMPDIR/neopbx-flaky` (or `FLAKY_CACHE`), so a second run fetches only what is new. GitHub's
API quota is shared by everyone who works on the repository: run it for a few days at a time,
not in a loop.

A failed job without a test name in its log (a download, a runner that shut down) is listed by
the step that failed.

## Fixing them

1. File an issue first: the test, the error, the run and job, what you think the cause is.
2. Find the cause. A race in the product is a product bug and gets fixed in the product. A race
   in the test gets a wait for the condition the test needs: the answer of a request, the page
   seeing a window closed, a counter reaching its value.
3. Never a longer sleep, a longer timeout, a retry around the test or a weaker assertion. They
   make the failure rarer and hide it.
4. Prove it. Reproduce the failure first, under load or with the slow step made slower (a
   delayed answer, a busy port range, one CPU), then run the fixed test many times the same
   way. Name the counts in the commit or the pull request: "old: 2 of 100 failed, new: 300 of
   300 passed at load 40".
5. One commit per test, with the issue's number at the end of the subject.
6. A check that depends on a limit of GitHub's runners, or on a part that is about to be
   removed, may move to the nightly run instead: its job goes into NIGHTLY in
   `.github/ci/jobs.py` with the issue that says why. Pull requests no longer run it, and a
   failed nightly run opens an issue.

## Patterns seen so far

- A click on a button that closes its own window can end the page before Playwright's click
  returns. Accept that error only when the page is closed (#734, #777).
- A reload right after a request was sent can cancel it. Wait for the answer (#772).
- A page learns that a window it opened was closed after the main process does. Wait until
  the page sees it closed before opening one of the same name (#776).
- A port from the kernel's ephemeral range can be taken by any socket between the check and
  the bind. The test stack takes ports below that range (#733).
- A fake clock read by goroutines the test does not wait for needs a lock (#758).
- A value made "different" by changing its random tail can come out the same (#735).
- A Swift Testing test runs off the main thread and in parallel with the others. Code that
  queues work on the main queue (CarPlay's coordinator) then races the test; such suites run
  on the main actor (#1080).
- A push wake and the app coming to the front both reconnected the SIP socket of a running
  app; the server keeps one socket per device, so the two replaced each other. The app opens
  one socket at a time (#1061).
