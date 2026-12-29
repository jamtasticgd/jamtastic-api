[![CI](https://github.com/jamtasticgd/jamtastic-api/actions/workflows/ci.yml/badge.svg)](https://github.com/jamtasticgd/jamtastic-api/actions/workflows/ci.yml)
[![Maintainability](https://qlty.sh/gh/jamtasticgd/projects/jamtastic-api/maintainability.svg)](https://qlty.sh/gh/jamtasticgd/projects/jamtastic-api)
[![Code Coverage](https://qlty.sh/gh/jamtasticgd/projects/jamtastic-api/coverage.svg)](https://qlty.sh/gh/jamtasticgd/projects/jamtastic-api)

# Jamtastic API

The JSON API behind [jamtastic.org](https://jamtastic.org): accounts, skills, and teams for game jams. The frontend lives in [jamtasticgd/jamtastic](https://github.com/jamtasticgd/jamtastic).

The endpoints are documented in [docs/api.md](docs/api.md).

## Stack

- Ruby 4.0, Rails 8.1 (API only), PostgreSQL 17
- Rodauth for authentication (JWT access tokens + refresh tokens)
- Pundit, Interactor actions, Blueprinter serializers
- Solid Queue, Solid Cache and Solid Cable, all in the primary database

## Setup

```zsh
git clone https://github.com/jamtasticgd/jamtastic-api.git
cd jamtastic-api
bin/setup
```

`bin/setup` copies `.env.example` to `.env`; adjust the database settings there if yours differ. Then start the server:

```zsh
bin/rails server
```

Emails sent in development open at http://localhost:3000/letter_opener.

In development, `bin/rails db:seed` (also run when `bin/setup` creates the database) adds sample accounts and teams. Log in as `ana@jamtastic.test`, `bia@`, `caio@`, `davi@`, `eva@`, `fabio@` or `gabi@jamtastic.test`, all with the password `password`. The sample teams live in two events: "Jam de Verão" (running now, with a theme) and "Jam de Outono" (already over). Ana owns a team with pending requests, has joined another and is waiting to join a third. "Café com Bugs" is closed. Running the seeds again creates nothing new, but puts the sample events and teams back as they were seeded (dates, name, description, approval, closed and event).

## Checks

```zsh
bundle exec parallel_rspec
bundle exec rubocop
bundle exec brakeman
bundle exec bundler-audit
```

## Deploy

The app runs on Fly.io (`fly.toml`, `Dockerfile`) on one shared-cpu-1x machine with 512 MB, set in `fly.toml`. Migrations run once per deploy as Fly's release command. The Solid Queue worker runs inside Puma (`SOLID_QUEUE_IN_PUMA`); authentication emails go through the queue once the request's transaction commits, and SMTP failures are retried for about an hour (`MailDeliveryJob`). The queue runs inside Puma, so a retry waits while Fly has the machine stopped and runs on the next request. It needs these secrets besides the database ones: `SECRET_KEY_BASE` (or `RAILS_MASTER_KEY`), `FRONTEND_URL`, `CORS_ORIGINS`, `APP_HOST`, `EMAIL_*`, and `SENTRY_DSN`. Production refuses to boot without `FRONTEND_URL` and `CORS_ORIGINS`. `CORS_ORIGINS` is comma-separated, and a `*` matches one host name segment; production uses `https://jamtastic.org,https://deploy-preview-*--jamtastic-teams.netlify.app` so Netlify deploy previews can call the API.

Give an account admin access (the `/admin/*` endpoints, and changing groups, companies and events) with `fly ssh console -C "bin/rails accounts:make_admin[email]"`.

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Open source under the [MIT License](LICENSE).
