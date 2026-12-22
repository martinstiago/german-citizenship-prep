# Einbürgerungstest-Training

A practice app for the German naturalization test ("Einbürgerungstest" / "Leben in Deutschland"), built as a
better alternative to the official BAMF Online-Testcenter. The interface is available in many languages (English by default); the questions and answers are in German, as in the test.

> **Disclaimer.** This is an independent, unofficial project. It is **not affiliated with, operated, reviewed or
> endorsed by the Bundesamt für Migration und Flüchtlinge (BAMF)** or any other authority. All rights to the questions,
> answers and images of the catalog "Leben in Deutschland" belong to the BAMF. Everything is provided without
> warranty; only the official test counts, so check [oet.bamf.de](https://oet.bamf.de/ords/oetut/f?p=514:1) for the
> current catalog.

The question catalog mirrors the official one at
[oet.bamf.de](https://oet.bamf.de/ords/oetut/f?p=514:1): 300 general questions plus 10 questions for each of
the 16 Bundesländer, with the original images. The catalog "Stand" and when it was last verified are recorded
in [`db/seeds/catalog.yml`](db/seeds/catalog.yml).

## Install

Use it in any browser, or install an app (all free; none of them is on an official store yet):

- **Android**: download the signed APK from the [latest release](https://github.com/martinstiago/german-citizenship-prep/releases/latest)
  (F-Droid is pending).
- **iPhone / iPad**: apps outside the App Store need a sideloading tool. Install [AltStore](https://altstore.io) or
  [SideStore](https://sidestore.io), then add this source and install the app from it:
  `https://raw.githubusercontent.com/martinstiago/german-citizenship-prep/main/native/ios/altstore/source.json`.
  The tool re-signs the app with your own free Apple ID, so Apple's limits apply: the app must be refreshed every 7 days
  (SideStore can do that in the background) and a free account may sideload 3 apps. Requires iOS 17 or later.
  On the iPhone you can also add the source with one tap: [AltStore / SideStore link](https://altdirect.app/?url=https://raw.githubusercontent.com/martinstiago/german-citizenship-prep/main/native/ios/altstore/source.json)
  (a third-party redirect that opens the source in your sideloading app; GitHub does not allow `altstore://` links).
- **Home Screen web app (iOS and Android, no account, no expiry)**: open the site in Safari or Chrome and choose "Add to
  Home Screen".

## Features

- **Fragenkatalog**: browse all 460 questions, search by text or number, filter by Bundesland or subject, paginated.
- **Instant feedback**: pick an answer and see the correct one; images open enlarged.
- **Probetest**: a mock test of 33 questions (30 general + 3 for your Bundesland), result shown at the end.
- **Keyboard**: `1`-`4` choose an answer, `Enter` checks it, arrow keys move between questions.
- **Dark mode** that follows your system and can be toggled.
- **Languages**: the interface follows your browser or device language, and can be changed with the globe button at the top of each page.
  Translations are machine-made and unreviewed apart from English and German; corrections are welcome.
  The privacy notice and disclaimer are shown in English where a translation has not been read through.
- **Installable and offline-capable (PWA)**: pages you have visited keep working without a connection. Browsers only
  offer installation over HTTPS (or on localhost).
- **Works without JavaScript**: Turbo and Stimulus are progressive enhancement only.

## Getting started

Requirements: [mise](https://mise.jdx.dev) 2026.8.0 or newer (installs Ruby). Install and
[activate](https://mise.jdx.dev/getting-started.html) it, then:

```bash
mise trust       # once: lets mise read this repository's mise.toml
mise install     # prebuilt Ruby, version from .ruby-version
bundle install   # gems from Gemfile.lock
bin/setup        # prepare the database and import the catalog
bin/dev          # http://localhost:3000
```

## Tests

```bash
bin/ci                       # standardrb, importmap audit, brakeman, seeds, unit and system tests
bin/rails test               # unit and integration tests
bin/rails test:system        # browser tests (headless Chrome)
```

## Catalog data

Questions live in `db/seeds/` (`questions.csv`, `question_topics.csv`, `topics.yml`, `catalog.yml`) and images in
`app/assets/images/questions/`. Re-import after changing them:

```bash
bin/rails catalog:import     # idempotent, keyed by (state, number)
```

When BAMF publishes a new "Stand", update the data and `catalog.yml`, then run
`bin/rails test test/models/catalog_test.rb`.

## Deployment

Deployed with [Kamal](https://kamal-deploy.org) to a single Docker host, plain HTTP by default (see
`config/deploy.yml` for HTTPS with Let's Encrypt). Nothing machine-specific is committed: the target comes from your
environment.

Prerequisites on the machine you deploy from: Docker with buildx, key-based SSH access to the server (the SSH user
needs to be in the server's `docker` group, or be root), and `config/master.key` (git-ignored; keep a backup, the
encrypted credentials can't be read without it). Commit your changes first: the image is built from a clean git
checkout, so uncommitted work isn't deployed.

```bash
export KAMAL_SERVER=<hostname or IP>   # the server to deploy to
export KAMAL_SSH_USER=<ssh user>       # optional, defaults to root

bin/kamal setup     # first time: boots kamal-proxy on port 80, builds, pushes and starts the app
bin/kamal deploy    # every later release
bin/kamal logs      # tail logs (aliases: console, shell, dbc)
```

Put the two `export` lines in your shell profile or a git-ignored `.envrc` so they stay out of the repo.

The database lives in the `german_citizenship_prep_storage` volume and is seeded when it is first created. After
changing catalog data, run `bin/kamal app exec "bin/rails catalog:import"`.
Keep the Ruby version in the `Dockerfile`'s `FROM` line equal to `.ruby-version` (a test checks it).

## Contributing and AI agents

Conventions, commands and the catalog-sync rule are in [`AGENTS.md`](AGENTS.md) (`CLAUDE.md` points to it),
which is written for coding agents but is just as useful for people.

## License and rights

The source code is © 2026 Tiago Araújo, released under the [MIT license](LICENSE).
The license covers the code only, **not the question catalog**: the questions, answers and images in `db/seeds/` and
`app/assets/images/questions/` are taken from the public catalog of the BAMF, who hold all rights to them. They are
included to let you practice, remain subject to the BAMF's terms, and are not relicensed here. If you reuse this
project, check that your use of the catalog is permitted.
