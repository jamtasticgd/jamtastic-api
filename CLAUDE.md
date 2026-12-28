# CLAUDE.md

Jamtastic API (module `Jamtastic`) is the JSON API behind jamtastic.org, a community for game jams: people sign up, list the skills they have, create teams that look for skills, and join them. The frontend is a separate React app (`jamtasticgd/jamtastic`). The API answers in Portuguese (pt-BR, the default), English or Spanish, chosen by the `X-Locale` header (`lib/jamtastic/request_locale.rb`); the frontend owns its own UI text.

Stack: Rails 8.1 (API only), Ruby 4.0, PostgreSQL, Rodauth (JWT + refresh tokens), Pundit, Interactor actions, Blueprinter, ActiveHash dictionaries, Solid Queue/Cache/Cable (all in the primary database), RSpec.

Folder rules load with the folder; read its CLAUDE.md first when you start work there: `spec/`, `app/actions/`, `app/controllers/`, `app/dictionaries/`, `config/locales/`.

## Read before you change

Read the doc before the change, and update it in the PR that changes what it describes:
- an endpoint, a request or a response: `docs/api.md` (the frontend is built against it)
- authentication, authorization or an outside service: `SECURITY.md`

## Review generated code

All code you generate or change (Ruby, specs, migrations, config) passes review by two separate `code-reviewer` agents before it's done, run at the same time; your own re-read doesn't count:
- With context: tell the first what the change is for and the decisions made; ask whether it does that and breaks nothing around it.
- Without context: give the second only the target (branch or worktree path), nothing else.
- Check each finding against the code, apply what holds, rerun after substantial fixes. If you reject a finding, say why in your reply.

## Commands

- `bin/setup`; `bin/rails server` (with `SOLID_QUEUE_IN_PUMA=true` in `.env` the job worker, which sends the emails, runs inside Puma); emails open at `/letter_opener` in development
- `bundle exec parallel_rspec [paths]` (`spec/CLAUDE.md`); `bundle exec rubocop` (includes the `Jamtastic/*` cops in `lib/rubocop/cop/jamtastic/`; when a convention changes, change its cop); `bundle exec brakeman`; `bundle exec bundler-audit`
- The Gemfile's 3-day `cooldown:` blocks gem versions newer than 3 days; for an urgent security release, `bundle update <gem> --cooldown 0`

## Architecture

- Rodauth (`app/misc/rodauth_main.rb`) serves every `/auth/*` endpoint as JSON. Controllers read the logged-in account from the JWT (`Current.account`); `require_account` answers 401 without one.
- Business logic lives in actions (`app/actions/<domain>/`, Interactor); controllers and jobs call them, actions don't call actions (chain them in a flow with `ApplicationOrganizer`). Check `result.success?`; a failed action exposes `result.record` (a model with errors) or `result.error` (a message), which `ApplicationController#render_failure` turns into a 422.
- `app/serializers/` Blueprinter classes shape every response; responses are rooted (`{ team: ... }`, `{ teams: [...] }`).
- `app/services/` (outside services, such as `ItchIO::JamPage`) return objects from `app/responses/`; `app/jobs/` Solid Queue jobs that call an action or service and log the result; `MailDeliveryJob` only retries mail delivery.
- Fixed value lists are `Dictionary` classes in `app/dictionaries/`, never model constants.
- Every controller action authorizes with Pundit; load records with `policy_scope(Model).find(...)` then `authorize record`.
- Scopes that filter by a related record are `by_<thing>`, never `of_<thing>`. Routes are RESTful and nested.

## Code style

- No comments in controllers, services or specs unless asked. Actions start with a YARD header (summary, `@!attribute [r]` per input, `@example`); keep it accurate.
- Ruby follows `.rubocop.yml` (double quotes, `[a, b]` arrays).
