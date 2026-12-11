# Einbürgerungstest-Training

A practice app for the German naturalisation test ("Einbürgerungstest" / "Leben in Deutschland"), built as a
better alternative to the official BAMF Online-Testcenter. The interface is in German.

The question catalogue mirrors the official one at
[oet.bamf.de](https://oet.bamf.de/ords/oetut/f?p=514:1): 300 general questions plus 10 questions for each of
the 16 Bundesländer, with the original images. The catalogue "Stand" and when it was last verified are recorded
in [`db/seeds/catalog.yml`](db/seeds/catalog.yml).

## Features

- **Fragenkatalog**: browse all 460 questions, search by text or number, filter by Bundesland or subject, paginated.
- **Instant feedback**: pick an answer and see the correct one; images open enlarged.
- **Probetest**: a mock test of 33 questions (30 general + 3 for your Bundesland), result shown at the end.
- **Keyboard**: `1`-`4` choose an answer, `Enter` checks it, arrow keys move between questions.
- **Dark mode** that follows your system and can be toggled.
- **Works without JavaScript**: Turbo and Stimulus are progressive enhancement only.

## Getting started

Requirements: [rv](https://rv.dev) (manages Ruby and gems). Install it, run `rv shell zsh` once and follow the
printed steps, then:

```bash
rv clean-install   # Ruby from .ruby-version + gems from Gemfile.lock
bin/setup          # prepare the database and import the catalogue
bin/dev            # http://localhost:3000
```

If `rv clean-install` fails with a connection reset, retry with `--max-concurrent-requests 4`.

## Tests

```bash
bin/ci                       # standardrb, importmap audit, brakeman, seeds, unit and system tests
bin/rails test               # unit and integration tests
bin/rails test:system        # browser tests (headless Chrome)
```

## Catalogue data

Questions live in `db/seeds/` (`questions.csv`, `question_topics.csv`, `topics.yml`, `catalog.yml`) and images in
`app/assets/images/questions/`. Re-import after changing them:

```bash
bin/rails catalog:import     # idempotent, keyed by (state, number)
```

When BAMF publishes a new "Stand", update the data and `catalog.yml`, then run
`bin/rails test test/models/catalog_test.rb`.

## Deployment

The app ships with a `Dockerfile` and [Kamal](https://kamal-deploy.org) config. `config/deploy.yml` is still the
generated template (placeholder image, host and server), so fill those in before deploying. Keep the
`RUBY_VERSION` in the `Dockerfile` equal to `.ruby-version`.

## Contributing and AI agents

Conventions, commands and the catalogue-sync rule are in [`AGENTS.md`](AGENTS.md) (`CLAUDE.md` points to it),
which is written for coding agents but is just as useful for people.
