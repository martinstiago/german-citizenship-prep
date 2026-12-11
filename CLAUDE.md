# German Citizenship Prep

Rails 8.1 app (SQLite, Propshaft, importmap, Turbo/Stimulus, tailwindcss-rails v4) — a better
alternative to the BAMF "Leben in Deutschland" Online-Testcenter. UI text is German (`config/locales/de.yml`).

- Toolchain: Ruby and gems come from [rv](https://rv.dev) (`rv clean-install`; `.ruby-version` is the source
  of truth — keep the `Dockerfile` `RUBY_VERSION` in step with it). Don't install gems with `bundle install`.
- Run: `bin/dev` · CI: `bin/ci` (standardrb, brakeman, importmap audit, seeds, tests, system tests)
- Data: `db/seeds/questions.csv` + `db/seeds/catalog.yml` → imported by `bin/rails catalog:import`
  (idempotent, keyed by `(state, number)`); `db/seeds.rb` just calls it.
- Images: `app/assets/images/questions/<general|state-slug>/<number>[-a<n>].png`

## Catalogue sync

The question catalogue must mirror https://oet.bamf.de/ords/oetut/f?p=514:1 exactly.
**On every build, before UI work, have an agent verify the CSV/DB against oet.bamf.de**: 300 general
questions + 10 per each of the 16 Bundesländer, exact texts, correct answers and images. If BAMF
published a new "Stand", update `questions.csv`, the images and `catalog.yml` (`stand`, `retrieved_on`),
then run `bin/rails catalog:import` and `bin/rails test test/models/catalog_test.rb`.

## Conventions

- Tailwind: CSS-first config in `app/assets/tailwind/application.css` (`@theme`), utilities in ERB,
  extract repetition into partials/helpers (not `@apply`). Never interpolate class names; helpers return
  complete class strings. Prefer CSS variants (`has-[:checked]:`, `data-[result=…]:`, `peer-*`) over JS.
- Icons: `icon(:name)` helper renders inline SVGs from `app/views/icons/`.
- Everything must work without JS; Stimulus controllers are progressive enhancement only.
- Answering is a side-effect-free GET (`/questions/:id?answer=N`).
