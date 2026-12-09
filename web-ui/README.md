# NeoPBX console (web-ui)

The web console's frontend: Svelte 5 (runes), SvelteKit 3 as a single-page app (adapter-static,
`ssr = false`), Vite 8, TypeScript (strict). The Go server (`neopbx-server`) carries the build in
its binary and serves it with the JSON API. It is a copy of NeoDesk's console kit (see
[UPSTREAM.md](UPSTREAM.md)), so NeoPBX looks and works like NeoDesk.

The app lives at the root: its pages have per-area console addresses (`/admin/people`,
`/admin/settings/mail`, `/supervisor/live`, `/phone`), while legacy addresses redirect cleanly.
The build writes `routes.json` next to `index.html`
(`vite-plugins/routes.ts`), and the server answers an address no page has with 404.
`NEOPBX_UI_BASE=/path` builds it for another base. [API-NEEDS.md](API-NEEDS.md) lists every address
the console calls and the shape of each answer.

## Commands

Node 22.23.5 (`.node-version` at the repository root) and npm 11. npm 10 cannot resolve the tree,
so use npm 11 through npx:

```sh
cd web-ui
npx -y npm@11.6.2 ci
npm run lint      # ESLint and Prettier
npm run check     # svelte-check, fails on warnings
npm test          # Vitest
npm run build     # writes build/
npm run dev       # Vite on :5173, the API and sockets go to NEOPBX_BACKEND (http://localhost:3376)
npx -y npm@11.6.2 audit --audit-level=high
```

The component kit (`/kit`) shows every component in every state. It is in the dev server, and in a
build made with `NEOPBX_KIT=1`; any other build answers 404 there.

Without a server, the fixture server answers the console's requests from `tests/fixtures`, signed
in as an owner, and the browser tests run against it:

```sh
NEOPBX_KIT=1 npm run build
node e2e/fixture-server.ts 4173                  # then open http://localhost:4173/kit
NEOPBX_FIXTURES=1 npx playwright test --project chromium
```

Against seeded servers of the test stack, `npx playwright test` signs the e2e accounts of
`e2e/roles.ts` in through the API first and runs every flow; [docs/test-stack.md](../docs/test-stack.md)
says how to start them, which variables the specs read and how to take screenshots
(`scripts/shots.ts`).

## Layout

```
boot/console-boot.js     the head of /console-boot.js, which the server sends with the boot object
src/
  app.html               loads /console-boot.js (theme, language, a11y before paint)
  routes/
    +layout.ts           ssr = false, trailingSlash = 'never'
    +layout.svelte       global CSS, the accessibility panel, the live regions
    (console)/           pages behind sign-in, inside the shell; +page.svelte is the start page
    (public)/            pages without a session (sign-in, setup, error pages)
  lib/
    api/                 client.ts (request, api, ApiError), console.ts (the bootstrap), one file per area
    i18n/                i18n.svelte.ts (t, tf, tn), format.ts (dates, numbers, sizes, money)
    shell/               the shell: sidebar, top bar, search, help, account menu, bell, session guard
    state/               shared state as .svelte.ts modules with $state
    settings/            the frame of settings pages and the settings search
    public/              the error pages and the start of public pages
    ui/                  components; ui/settings holds the parts of settings pages
    util/                pure helpers (display.ts, storage.ts)
    styles/              tokens.css, base.css, a11y.css (the only global CSS)
    nav.ts               link() for hrefs (adds the base)
static/                  fonts (IBM Plex, Material Symbols subset), flags, the NeoPBX logo files
tests/unit/              Vitest; tests/fixtures holds the server's answers
e2e/                     Playwright: fixtures (problems, axe), roles, global setup, the fixture server
```

Imports inside the app use `#lib/...` with the file extension (`#lib/api/client.ts`,
`#lib/ui/Button.svelte`). There is no barrel file.

## Adding a page

1. Make the folder under `src/routes/(console)/` (or `(public)/` for a page without a session) with
   a `+page.svelte`. Its `<h1>` is the page's name; call `setPageTitle()` only when the name is not
   the navigation's.
2. The server adds the page to the navigation it sends (`nav` in the bootstrap, with its section,
   icon and whether it is a core page). The shell never adds pages, so nothing in the web app lists
   it.
3. Put the area's calls in `src/lib/api/<area>.ts`: one typed function per call, a valibot schema
   per answer (`api(wrapped(Schema), '/api/...')`). Add the shapes to the server's OpenAPI file in
   the same change.
4. Add every string to all 26 language files in `neopbx-server/console/static/files/lang` (two
   spaces, keys sorted). `tests/unit/lang-files.test.ts` fails on a key en.json lacks, a language
   missing a key, an empty text, a key nothing uses and a German "Sie".
5. Settings go through `SettingsPageFrame` or `ui/settings/SettingsPage`, and each setting gets a
   row in `src/lib/settings/search-index.ts` so the searches find it.
6. Show new components in the kit (`src/routes/(console)/kit/+page.svelte`) in every state.
7. Write unit tests in `tests/unit/` that fail when the behaviour breaks; check that they do.

## Rules a page follows

These are NeoDesk's design rules; lint, svelte-check, the unit tests and the browser tests check
most of them.

Look:

- Sentence case everywhere; no uppercase or letter-spaced labels.
- No pills, badges, counter bubbles or "beta" tags. Status is a word with a mark (`Status`, tones
  good, waiting, neutral, warning, danger with fixed meanings). Categories use the one quiet `Tag`.
- Flat ([design/console/README.md](../design/console/README.md#flat)): a page is one surface. No
  cards, panels, tinted boxes or bars at an element's edge; tables, row lists, facts and plain
  text, with one hairline between rows. Something that needs attention is an `AttentionRow`, a
  message a `Notice`. `e2e/flat/flat.spec.ts` walks the pages and fails on the ruled-out looks.
  Numbers in sentences, never the same number twice.
- One primary button per view, filled; every other button is a text button (the default
  `Button`), never an outlined box. Destructive actions apart (`danger-quiet` on the page, `danger`
  only as a dialog's answer). A button that asks first ends in "…".
- Icons only where they help scanning; icon-only buttons only for close, row menu, copy and
  chevron (`IconButton` with a `label`). Menu items and common verbs get an icon before the label,
  one icon per meaning (`ICONS` in `util/display.ts`).
- No gradients, blur, glow, decorative shadows, load animations or `transition: all`. Corners 2 to
  4 px. Motion only for state, 150 ms or less (`var(--motion)`, 0 under reduced motion).
- One left edge per page. `--content-max` 1600 px; text keeps about 640 px (`--measure`);
  `.page-cols` is the main column plus a 360 px side column from 1200 px.
- Tokens only (`var(--text)`, `var(--space-3)`): no new colours or sizes, no `!important`, no
  `style="..."` (only computed geometry, as `style:width={px}`), logical properties
  (`margin-inline-start`) so right-to-left works.
- Mono only for values people copy.

Behaviour:

- Settings: one column, label above, hint below, an effect line ("Applies right away", "After a
  restart"), one save per form, the danger zone at the end.
- Every action says it worked or why not, near where the person acted. Every list has a loading,
  an empty and an error state, one sentence each, the error with Try again.
- Sheets for creating or editing with more than about four fields and for an item's details;
  centred dialogs for confirmations and one to three fields.
- Charts only with real stored data.
- `can('permission')` from `state/session.svelte.ts` hides what would fail. The server checks every
  request; never use `can()` to show more.

Text:

- No visible string literals in markup (`local/no-literal-ui-text`). `t('key')` for keys in the
  files, `tf('key', 'English fallback')` for a key the server may not have yet,
  `tn(one, other, count)` for counts. Every string is in all 26 languages. German says "du", never
  "Sie".
- Dates, times, numbers and sizes only through `#lib/i18n/format.ts` (`format/no-raw-format`).
- Everything from people or the server is text: `{value}`, never `{@html}`.

Svelte:

- Runes only: `$state`, `$derived`, `$effect`, `$props`, `$bindable`. No `export let`, no stores,
  no slots, no `on:click`. Shared state is a class with `$state` fields in a `.svelte.ts` module.
- `$effect` only for the outside world (DOM APIs, timers, sockets); derive values with `$derived`.
- Popups register with `openPopup()` (`ui/popups.svelte.ts`): one is open at a time. Escape closes
  the top dialog, sheet or menu and focus goes back to what opened it.
- Every control has an accessible name. Touch targets are at least 44 px on coarse pointers.

Live data: `poll()` and `socket()` from `state/live.ts` (backoff, a hidden tab makes no requests,
"Pause live updates" holds them); the console's event socket is `onConsoleEvents()` in
`shell/live-events.svelte.ts`.

Storage: `readPref` / `writePref` from `util/storage.ts` for per-browser preferences only, never
tokens or secrets.

Screenshots of a page go into its pull request: 390, 768 and 1440 px wide, light and dark, and in
German and Arabic when the layout depends on the language.
