# Security

What the Jamtastic API protects, what it trusts, and what is out of scope. Read it before changing authentication, authorization or an outside service, and update it in the same PR when one of those changes.

## What we protect

1. **Accounts**: emails, password hashes (bcrypt, in `accounts.password_hash`) and refresh tokens (`account_jwt_refresh_keys`). Accounts made before Rodauth kept their Devise bcrypt hash, which Rodauth checks as is.
2. **Contact details**: an account's email and Telegram handle are returned only to the account itself (`GET /me`) and to admins (`/admin/*`). Team pages show members' names only.
3. **Who changes what**: besides admins, only a team's owner deletes it or removes others, and only the owner edits it or approves members; a member only removes their own membership. Only admins (`accounts.admin`, set from the console) change groups and companies, and create, change or delete events, and only they use `/admin/*`: they see every account, team and membership, and delete accounts, teams, memberships and companies. No one can delete an admin account through the API, and deleting an account deletes the teams it owns.
4. **Production secrets**: `SECRET_KEY_BASE` (signs the JWTs and HMACs the email tokens; rotating it logs everyone out and voids every emailed link), the database and SMTP credentials, and the Sentry key. They live in Fly secrets, never in the repo.

## How authentication works

- Rodauth serves `/auth/*` as JSON only. Login returns a short-lived access token (JWT, 30 minutes) and a single-use refresh token (14 days); every refresh rotates it, and logout deletes it.
- Accounts made before Rodauth that never confirmed their email got a fresh verification key in the migration, so `verify-account-resend` sends them a new link.
- An account can't log in until it verifies its email. Verification and password reset links point at the frontend (`FRONTEND_URL`), which posts the key back.
- Those emails go through the job queue (`MailDeliveryJob`), so the link and its key sit in the job's arguments in `solid_queue_jobs` until the row is cleared. The job doesn't log its arguments, so keys stay out of the logs.
- A password reset request answers the same whether the email has an account or not, so the endpoint doesn't reveal who has one.
- Rack::Attack throttles the login, signup, reset and resend endpoints per IP and per email (`config/initializers/rack_attack.rb`). In production its counters live in `Rails.cache` (Solid Cache, in the database), so they survive restarts.
- CORS only allows the origins in `CORS_ORIGINS`. A `*` in an origin matches one segment of a host name (`lib/jamtastic/cors_origins.rb`); production allows `https://jamtastic.org` and the Netlify deploy previews, `https://deploy-preview-*--jamtastic-teams.netlify.app`. The pattern can't tell a real preview from another Netlify site with a matching name, so treat it as allowing any page. That's acceptable because CORS guards nothing here: the API takes bearer tokens, not cookies, and tokens live in each origin's own localStorage, so an allowed page can only use tokens its own visitors type into it. The real risk is phishing: Netlify builds previews for pull requests from forks too, so anyone can put a page on an allowed origin and send people a link. Turn off deploy previews for forks in Netlify if that matters more than previews working.

## What we don't trust

- **Every visitor and every account.** Anyone can create an account, so a login protects nothing on its own: every controller action authorizes with Pundit (`verify_authorized`) and loads records through `policy_scope`.
- **Request bodies.** Controllers read params with `params.expect`; skill codes are checked against the `Skill` dictionary, and languages (`X-Locale` and an account's `language`) against `Language`'s fixed list.
- **itch.io pages.** `GET /itch_io/jam` is the only place the API makes a request on a user's behalf. Only admins can call it. The service (`ItchIO::JamPage`) never requests the URL it was given: it takes the jam's slug from a link on `itch.io` and builds `https://itch.io/jam/<slug>` itself, so it can't be pointed at another host or an internal address. It follows no redirects, gives up when connecting or a read takes over 5 seconds, or when the body takes over 10 seconds or 2 MB. It keeps only the page's title and the jam's dates, and the admin reviews them before anything is saved.

## Who we trust

**Fly.io** (hosting, Postgres), the **SMTP provider** and **Sentry**. A breach on their side is out of scope here. itch.io isn't on this list: we read its jam pages, and treat what they say as untrusted input.
