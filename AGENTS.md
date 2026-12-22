# AGENTS.md

Rails 8.1 app (SQLite, Propshaft, importmap, Turbo/Stimulus, tailwindcss-rails v4, no JS build step): a better
alternative to the BAMF "Leben in Deutschland" Online-Testcenter. The UI is translated into the languages Google Translate offers (`config/locales/`, default English (US));
questions and answers are always German.
For the product overview see `README.md`.

## Setup and commands

- Toolchain is [rv](https://rv.dev): `rv clean-install` installs Ruby (from `.ruby-version`) and the gems from
  `Gemfile.lock`. If a download resets the connection, use `rv clean-install --max-concurrent-requests 4`.
- Don't install gems with `bundle install`. To change dependencies use `bundle update` / `bundle lock`
  (rv doesn't resolve yet), then `rv clean-install`.
- `.ruby-version` is the source of truth for Ruby; keep the `FROM` tag and digest in the `Dockerfile` in step with it.
- `bin/setup` prepares the database; `bin/dev` runs the app (`Procfile.dev`: Puma + Tailwind watcher).
- `bin/ci` runs everything: standardrb, importmap audit, brakeman, seeds, Rails tests, system tests.
  It must pass before you commit. Fix style with `bin/standardrb --fix`.
- One test: `bin/rails test test/models/question_test.rb:12`. System tests only: `bin/rails test:system`.

## Layout

- `app/models`: `Question` (state `nil` = general), `Alternative`, `Topic`, `MockTest` (33 questions: 30 general +
  3 for the chosen Bundesland, pass mark 17). `app/controllers`: `questions`, `mock_tests`.
- `app/views/icons/` inline SVGs, `app/javascript/controllers/` Stimulus, `app/assets/tailwind/application.css`.
- Data: `db/seeds/questions.csv`, `question_topics.csv`, `topics.yml`, `catalog.yml`, imported by
  `bin/rails catalog:import` (`lib/tasks/catalog.rake`; idempotent, keyed by `(state, number)`; `db/seeds.rb`
  just calls it).
- Images: `app/assets/images/questions/<general|state-slug>/<number>[-a<n>].png`.

## GitHub automation and protection

- `.github/dependabot.yml`: weekly grouped updates (gems, Actions, Docker, Gradle, Swift) with a 7-day cooldown; security
  updates are not delayed. Minor and patch gem, Gradle and Docker PRs merge themselves once the required checks pass;
  review the rest (majors, Swift, Actions). Merging does not deploy.
- Workflows are locked in `.github/workflows/actions.lock`. After changing any `uses:` run `gh actions-lock`
  (`gh extension install github/gh-actions-lock`) and commit the lockfile; never edit it by hand.
- A new action from outside GitHub must also be added to the repository's allowed actions (Settings > Actions).
- `main` and `v*` tags are protected by rulesets (checks and CodeQL results required; repository admins may bypass).
- Releases are immutable: create them as drafts, attach every file, then publish.

## Deployment

- Kamal to a single Docker host, HTTP only, local registry (`localhost:5555`). The target is read from the
  environment (`KAMAL_SERVER`, optional `KAMAL_SSH_USER`); ask the user for them, and **never write server
  addresses, usernames or other personal/infrastructure details into the repo, docs or commits** (it is open source).
- HTTPS: with `APP_HOST` set (public host name, in the git-ignored `.envrc` next to `KAMAL_SERVER`) kamal-proxy serves
  HTTPS with its own Let's Encrypt certificate and Rails enforces it (`config/environments/production.rb`: assume/force
  SSL, HSTS, only that host, `/up` exempt). Needs the name to resolve to the server and ports 80 and 443 to reach it
  (router port forwarding; DNS-only record if Cloudflare hosts the DNS, never proxied). Without `APP_HOST` the app is
  plain HTTP. Never write the real host name into tracked files; docs use `your.host`.
- Android release: see `native/README.md` ("Releasing the Android app"). The package id
  `dev.tiago_araujo.einbuergerungstest` and the app's public web address are public by nature (store listing, F-Droid
  metadata); the server's IP, SSH user and LAN addresses and all signing material stay private. The operator contact
  shown on `/privacy` comes from `PRIVACY_CONTACT` (git-ignored `.envrc`, passed by `config/deploy.yml`).
- `bin/kamal setup` once, then `bin/kamal deploy`. Needs local Docker + buildx and the git-ignored
  `config/master.key`. Commit first: the image is built from a clean git checkout.
- `bin/kamal config` prints secrets: never show its output. Don't run `bin/kamal remove` without asking.
- After changing catalog data: `bin/kamal app exec "bin/rails catalog:import"` (`db:prepare` only seeds a new DB).

## Catalog sync

The question catalog must mirror https://oet.bamf.de/ords/oetut/f?p=514:1 exactly.
**On every build, before UI work, have an agent verify the CSV/DB against oet.bamf.de**: 300 general
questions + 10 per each of the 16 Bundesländer, exact texts, correct answers and images. If BAMF
published a new "Stand", update `questions.csv`, the images and `catalog.yml` (`stand`, `retrieved_on`),
then run `bin/rails catalog:import` and `bin/rails test test/models/catalog_test.rb`.

## Conventions

- Tailwind: CSS-first config in `app/assets/tailwind/application.css` (`@theme`), utilities in ERB,
  extract repetition into partials/helpers (not `@apply`). Never interpolate class names; helpers return
  complete class strings. Prefer CSS variants (`has-[:checked]:`, `data-[result=…]:`, `peer-*`) over JS.
- Mobile first: phones, tablets and foldables are supported. Touch targets must be >=44px (`pointer-coarse:min-h-11`;
  desktop stays dense), pages never scroll sideways, and content respects safe areas (`px-safe`, `env(safe-area-inset-*)`,
  `viewport-fit=cover`). Use `dvh`/`dvw`, never `vh`/`vw`.
- Foldables: `dual-screen:` is a variant for a window spanned across a hinge (`horizontal-viewport-segments: 2`) and
  `grid-cols-segments` puts one pane on each screen with the hinge as the gap. Nothing may straddle the hinge.
  `short:` targets short landscape viewports. All defined in `app/assets/tailwind/application.css`.
- Icons: `icon(:name)` helper renders inline SVGs from `app/views/icons/`.
- Everything must work without JS; Stimulus controllers are progressive enhancement only.
- Answering is a side-effect-free GET (`/questions/:id?answer=N`). The mock test (kept in the session) is the
  only write in the app, apart from the cookie that remembers a chosen language.
- User-facing strings go in `config/locales/en-US.yml` (the source, US English) and every other file there: a test
  fails when a language lacks a key or placeholder. The privacy notice and disclaimer are the exception:
  only the languages in `UiLocale::LEGAL` have them (others show English), so change them in all of those together. Avoid plural forms (`"Questions: %{count}"`). The native apps take their tab titles
  (`native.*`) from these files: Android in its Gradle build; iOS through `bin/native-strings` (git-ignored output,
  run it before building the iOS app).
- Documentation, comments and store texts are in US English.
- Native apps (Hotwire Native, `native/`): the same pages are served to them. Use `hotwire_native_app?` to drop web
  chrome (header/footer are already hidden). Behavior comes from the path configuration in
  `public/configurations/{android,ios}_v1.json` (keep both identical; bump to `_v2` for incompatible changes, apps in
  the wild still read `_v1`). The service worker is not registered inside the apps.
- iOS app (`native/ios`, xtool + simbox on Linux, see `native/README.md`): the bundle id in `xtool.yml` is permanent
  (users know the app by it). It is distributed free as an unsigned IPA through an AltStore/SideStore source
  (`altstore/source.json`, updated only with `bin/update-source`; a test keeps it in step with `Info.plist`), one GitHub
  release `v<version>` carries the APK and the IPA (same version number on both platforms). `Resources/path-configuration.json` must be a
  real copy of `public/configurations/ios_v1.json` (a symlink breaks installation; a test checks it). Don't put a server
  address in `Info.plist` beyond the `localhost` default.
- PWA: `app/views/pwa/` (manifest + service worker, routed in `config/routes.rb`), icons in `public/icon*`, service
  worker registered in `app/javascript/application.js`. It is progressive enhancement and only active on HTTPS or
  localhost. Bump `VERSION` in `service-worker.js` when its caching strategy changes. Answers (`?answer=`) and the
  mock test are never cached.

## Testing

- Minitest with fixtures in `test/fixtures`; `CatalogBuilder` in `test/test_helper.rb` builds valid questions.
- `test/system/responsive_test.rb` emulates phones, tablets and a hinge (CDP) and checks overflow, 44px targets and the fold.
- System tests run headless Chrome. `test/application_system_test_case.rb` works around Capybara 3.40 vs
  Chrome 159 (`* is not a valid URL`); remove that override once Capybara fixes it.
- Add or update tests for the behavior you change.

## Boundaries

- Don't edit `questions.csv` or the question images without verifying against BAMF.
- Never commit secrets (`config/master.key`, `.env*`). Don't push or open PRs unless asked.
- Commits: short imperative subject, as in the existing history.
