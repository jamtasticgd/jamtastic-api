# Jamtastic API

JSON only. Send `Content-Type: application/json` and `Accept: application/json` on every request. Keys are `snake_case`.

## Languages

The API has texts in Portuguese (`pt-BR`, the default), English (`en`) and Spanish (`es`). Send `X-Locale: en` to get errors, messages and skill names in that language; without the header, or with another value, they come in Portuguese. `Accept-Language` is ignored, because browsers send it on their own. What people write (names, descriptions, themes) isn't translated.

Each account also has a `language`, used for the emails sent to it. It doesn't change the API's answers: send the header for that.

Authenticated endpoints read `Authorization: Bearer <access_token>`.

## Errors

| Status | Body |
| --- | --- |
| 401 | `{ "error": "..." }`: missing or expired access token. Refresh it and retry once. |
| 403 | `{ "error": "..." }`: the account can't do this. |
| 404 | `{ "error": "..." }` |
| 422 | `{ "errors": [{ "field": "name", "message": "..." }] }`: `field` is `null` for errors that aren't about one field. |

Authentication endpoints (`/auth/*`) use Rodauth's format instead: `{ "error": "...", "field-error": ["email", "..."] }`. A wrong password answers 401 with a `field-error`; don't refresh the token for that one. An unverified account trying to log in gets 403. Responses that don't log anyone in (`create-account`, `reset-password-request`…) may include an anonymous `access_token`: ignore it.

## Authentication (`/auth`)

Access tokens are short-lived JWTs. Refresh tokens are single-use: every refresh returns a new pair.

| Request | Body | Success |
| --- | --- | --- |
| `POST /auth/create-account` | `email`, `password`, `name`, `telegram` (optional), `skills` (optional, array of skill codes), `language` (optional, `pt-BR`, `en` or `es`; `pt-BR` when not sent) | `200 { "success": "..." }`. Queues a verification email linking to `<FRONTEND_URL>/verify-account?key=<key>`. The account can't log in until it's verified. |
| `POST /auth/verify-account-resend` | `email` | `200 { "success": "..." }` |
| `POST /auth/verify-account` | `key` | `200 { "success": "...", "access_token": "...", "refresh_token": "..." }`. Logs the account in. |
| `POST /auth/login` | `email`, `password` | `200 { "success": "...", "access_token": "...", "refresh_token": "..." }` |
| `POST /auth/jwt-refresh` | `refresh_token` (also send the current, possibly expired, `Authorization` header) | `200 { "access_token": "...", "refresh_token": "..." }` |
| `POST /auth/logout` | `refresh_token` | `200 { "success": "..." }` |
| `POST /auth/reset-password-request` | `email` | `200 { "success": "..." }`, whether or not the email has an account. Queues an email linking to `<FRONTEND_URL>/reset-password?key=<key>`. |
| `POST /auth/reset-password` | `key`, `password` | `200 { "success": "..." }` |
| `POST /auth/change-password` | `password` (current), `new_password` | `200 { "success": "..." }` (authenticated) |

Emails go out through the job queue, so a `200` means the email was queued, not delivered. A failed delivery is retried for about an hour.

Passwords need at least 8 characters.

## Account

### `GET /me` (authenticated)

```json
{ "account": { "id": "uuid", "name": "Ana", "email": "ana@example.com", "telegram": "ana", "language": "pt-BR", "skills": ["code", "art"], "admin": false } }
```

### `PATCH /me` (authenticated)

Body: `{ "account": { "name": "...", "telegram": "...", "language": "en", "skills": ["code"] } }`. Every key is optional. `skills` replaces the whole list. Returns the account like `GET /me`.

### `GET /me/teams` (authenticated)

The teams the account owns, has joined or is waiting to join, newest first: `{ "teams": [TeamSummary + "membership"] }`, where each team also has its `event`, and `membership` is the account's `{ "id", "kind", "approved" }` in that team, as in `GET /events/:event_slug/teams/:slug`. `kind: "admin"` marks the teams it owns; `approved: false` marks a request still waiting for the owner.

## Skills

### `GET /skills`

```json
{ "skills": [{ "code": "art", "name": "Arte" }, { "code": "audio", "name": "Áudio" }, { "code": "code", "name": "Programação" }, { "code": "game_design", "name": "Game design" }, { "code": "writing", "name": "Escrita" }] }
```

## Events

An event is a game jam. Teams are made per event: every team belongs to exactly one.

### Event

```json
{
  "id": "uuid",
  "slug": "jam-de-verao",
  "name": "Jam de Verão",
  "description": "...",
  "theme": "Maré alta",
  "starts_at": "2026-12-20T00:00:00Z",
  "ends_at": "2026-12-23T23:59:59Z",
  "itch_io_url": "https://itch.io/jam/jam-de-verao",
  "teams_count": 4
}
```

`slug` identifies the event in URLs, see [Slugs](#slugs). `description` and `theme` can be `null` (the theme is usually revealed when the jam starts). `itch_io_url` is the jam's page on itch.io, or `null` when the jam isn't there; link to it so people can submit their games. A team's `event` is the short form `{ "id", "slug", "name", "starts_at", "ends_at" }`.

### Slugs

Events and teams have a `slug` made from their name when they're created (`"Jam de Verão"` → `jam-de-verao`). The API makes it; it can't be sent. An event's slug is unique among events and a team's is unique within its event, so a team is found by both: `/events/jam-de-verao/teams/pixel-pirates`. When a slug is taken, the next one gets a number (`pixel-pirates-2`). `new` is never a slug. Renaming an event or a team keeps its slug, so shared links still work.

Wherever a path takes an event's slug (`:slug` in `/events/:slug`, `:event_slug` elsewhere) its `id` works too, for clients that don't use slugs yet.

### `GET /events`

`{ "events": [Event] }`: running events first (latest start first), then upcoming ones (soonest first), then past ones (latest start first). Public.

### `GET /events/:slug`

`{ "event": Event }`. Public.

### `GET /events/:event_slug/teams`

`{ "teams": [TeamSummary] }` for that event: open teams first, then closed ones, each newest first. Public.

### `POST /events/:event_slug/teams` (authenticated)

Body: `{ "team": { "name": "...", "description": "...", "approve_new_members": true, "closed": false, "skills": ["code"] } }`. `closed` is optional and defaults to `false`. Returns `201 { "team": TeamDetail }`; the creator is the owner. Returns `404` when the event doesn't exist, and `422 { "errors": [{ "field": null, "message": "Esta jam já terminou e não aceita novos times." }] }` when the event has ended. An event that hasn't started yet takes teams.

Admins manage events, see [Admin only](#admin-only).

## Teams

A team has one owner (the account that created it, `kind: "admin"`) and members (`kind: "member"`). When `approve_new_members` is `true`, people who join wait in `pending_members` until the owner approves them; otherwise they join approved.

### Team summary

```json
{
  "id": "uuid",
  "slug": "pixel-pirates",
  "name": "Pixel Pirates",
  "description": "...",
  "approve_new_members": true,
  "closed": false,
  "skills": ["code", "audio"],
  "members_count": 3,
  "event": { "id": "uuid", "slug": "jam-de-verao", "name": "Jam de Verão", "starts_at": "2026-12-19T12:00:00Z", "ends_at": "2026-12-23T12:00:00Z" },
  "owner": { "id": "uuid", "name": "Ana" },
  "created_at": "2026-12-21T12:00:00Z"
}
```

`slug` is unique within the event: use it with the event's slug, see [Slugs](#slugs). `event` is the team's event (game jam), with its dates so a client can tell whether it has ended. `skills` are the skills the team is looking for. A `closed` team takes no new members: its owner closed it, usually because it's full. `members_count` counts approved members, the owner included.

### `GET /teams`

`{ "teams": [TeamSummary] }`: the teams of every event (each has its `event`), open ones first, then closed ones, each newest first. To list one jam's teams use `GET /events/:event_slug/teams`.

### `GET /events/:event_slug/teams/:slug`

Authentication is optional. Returns `404` when the team belongs to another event.

```json
{
  "team": {
    "...every TeamSummary key": "...",
    "members": [{ "id": "membership uuid", "kind": "admin", "approved": true, "account": { "id": "uuid", "name": "Ana" } }],
    "pending_members": [],
    "membership": { "id": "uuid", "kind": "member", "approved": false }
  }
}
```

- `members`: approved memberships, owner first.
- `pending_members`: present only when the current account owns the team.
- `membership`: the current account's membership, or `null` (also `null` when not logged in).

### `PATCH /events/:event_slug/teams/:slug` (owner)

Same body as create, every key optional. A team never changes event. `skills` replaces the whole list. Returns `200 { "team": TeamDetail }`.

### `DELETE /events/:event_slug/teams/:slug` (owner)

`204`.

### Without the event

Kept for clients that don't use the routes under `/events/:event_slug` yet; prefer those. They take the team's `id`, never its slug, which another event's team can share. Bodies and responses are the same.

- `GET`, `PATCH` and `DELETE /teams/:id`
- `POST /teams`, with the event's `id` as `event_id` in `team`: without it, or with an unknown one, the answer is `422` with an error on `event`
- `POST /teams/:team_id/memberships`, `DELETE /teams/:team_id/memberships/:id` and `POST /teams/:team_id/memberships/:membership_id/approval`

## Memberships

### `POST /events/:event_slug/teams/:team_slug/memberships` (authenticated)

Joins the team. Returns `201 { "membership": { "id", "kind", "approved" } }`; `approved` is `false` when the team approves new members. Returns `422` when the account is already in the team (approved or pending), when the team is closed, or when the team's event has ended (`"Esta jam já terminou e não aceita novos membros."`). Closing a team keeps its pending requests: the owner can still approve or reject them. When the event ends, the owner can still reject them but no longer approve them.

### `DELETE /events/:event_slug/teams/:team_slug/memberships/:id` (authenticated)

The owner removes anyone but themselves; a member removes only their own membership (leaving the team or cancelling a pending request). Returns `204`. Returns `403` otherwise, including when the owner tries to remove their own membership (they delete the team instead).

### `POST /events/:event_slug/teams/:team_slug/memberships/:membership_id/approval` (owner)

Approves a pending membership. Returns `200 { "membership": {...} }`, or `422` when it's already approved or when the team's event has ended.

## Admin only

Accounts with `admin: true` (`GET /me` returns it) can call these. Make an account admin with `bin/rails accounts:make_admin[email]`. Any other account gets 403, or 404 when it asks for one record under `/admin`, and no token gets 401.

- `PATCH /groups/:name`, body `{ "group": { "member_count": 330 } }`: updates a community group's member count (`telegram`). Returns `{ "group": { "name", "member_count", "updated_at" } }`.
- `POST /companies`, body `{ "company": { "name", "email", "facebook", "twitter", "url", "logo" } }`: only `name` is required. Returns `201 { "company": {...} }`.
- `GET /itch_io/jam?url=https://itch.io/jam/...`: reads a jam's name and dates from its itch.io page so the admin can review them before creating the event. Saves nothing. Returns `{ "jam": { "url", "name", "starts_at", "ends_at" } }`, where `url` is the jam's own link (a link to a page inside the jam, such as its entries, works too) and the dates are when submissions open and close. Returns `422` when the link isn't an itch.io jam (`"Este não é o link de uma jam do itch.io."`) or the page can't be read (the jam doesn't exist, or itch.io is down or changed its page); the admin can then fill the form by hand.
- `POST /events`, body `{ "event": { "name", "description", "theme", "starts_at", "ends_at", "itch_io_url" } }`: `name`, `starts_at` and `ends_at` are required and `ends_at` must be after `starts_at`. `itch_io_url` is optional, must be an itch.io jam link and is stored as the jam's own link; two events can't have the same one. `null` or an empty string removes it. Returns `201 { "event": Event }`.
- `PATCH /events/:slug`, same body, every key optional. Returns `200 { "event": Event }`.
- `DELETE /events/:slug`: `204`. Returns `422` while the event has teams (they aren't deleted along with it).

### Lists

`GET /admin/accounts` and `GET /admin/teams` return 50 records a page, newest first. Query parameters: `page` (from 1, default 1) and `q` (optional; matches part of an account's name or email, or of a team's name, ignoring case). Both add `"meta": { "page": 1, "per_page": 50, "total": 120 }`, where `total` counts every match.

An admin account (`AdminAccount`) is the `GET /me` account plus `status` (`unverified`, `verified` or `closed`) and `created_at`: `{ "id", "name", "email", "telegram", "language", "skills", "admin", "status", "created_at" }`.

### `GET /admin/accounts`

`{ "accounts": [AdminAccount], "meta": {...} }`.

### `GET /admin/accounts/:id`

`{ "account": AdminAccount + "memberships" }`, where `memberships` lists every team it owns, joined or asked to join, oldest first: `[{ "id", "kind", "approved", "created_at", "team": { "id", "name", "event" } }]`, with the team's jam in `event` as in [Team summary](#team-summary). `kind: "admin"` is a team it owns.

### `DELETE /admin/accounts/:id`

`204`. Deletes the account, its skills and memberships, and the teams it owns. Admin accounts can't be deleted (403).

### `GET /admin/teams`

`{ "teams": [TeamSummary], "meta": {...} }`, where `owner` also has `email` and `telegram`.

### `GET /admin/teams/:id`

`{ "team": TeamSummary + "members" }`, where `members` lists every membership, pending ones included: `[{ "id", "kind", "approved", "created_at", "account": { "id", "name", "email", "telegram" } }]`, the owner first, then approved members, then pending ones, each oldest first.

### `DELETE /admin/teams/:id`

`204`. Deletes the team with its memberships.

### `DELETE /admin/teams/:team_id/memberships/:id`

`204`. Removes a member or a pending request from the team. The owner's membership can't be removed (403): delete the team instead.

### `GET /admin/companies`

`{ "companies": [{ "id", "name", "email", "facebook", "twitter", "url", "logo", "created_at" }] }`, by name.

### `DELETE /admin/companies/:id`

`204`.

### `GET /admin/groups`

`{ "groups": [{ "name", "member_count", "updated_at" }] }`, by name.
