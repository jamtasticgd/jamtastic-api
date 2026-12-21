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

## Checks

```zsh
bundle exec parallel_rspec
bundle exec rubocop
bundle exec brakeman
bundle exec bundler-audit
```

## Deploy

The app runs on Fly.io (`fly.toml`, `Dockerfile`). The Solid Queue worker runs inside Puma (`SOLID_QUEUE_IN_PUMA`). It needs these secrets besides the database ones: `SECRET_KEY_BASE`, `FRONTEND_URL`, `CORS_ORIGINS`, `APP_HOST`, `EMAIL_*`, `SENTRY_DSN` and `NEW_RELIC_LICENSE_KEY`.

Contributions are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).
