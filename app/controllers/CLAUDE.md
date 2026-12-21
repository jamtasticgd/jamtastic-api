# Controllers

- Every action authorizes with Pundit (`after_action :verify_authorized`; only `RodauthController` skips it). Load records with `policy_scope(Model).find(...)`, then `authorize record`, never a bare `Model.find` (`Jamtastic/ControllerFindThroughPolicyScope`). Authorize before anything else in the action (`Jamtastic/ControllerAuthorizeFirst`).
- `before_action :require_account` on actions that need a login: it answers 401 in Rodauth's JSON format. Public actions read `current_account`, which is `nil` without a valid token.
- Read params with `params.expect`. Responses are rooted JSON built with a serializer from `app/serializers/`; failures go through `render_failure(result)` (422 `{ errors: [{ field, message }] }`). 403 and 404 come from the `rescue_from`s in `ApplicationController`.
- Preload what the serializer reads (`includes(...)`); Prosopite fails a spec on an N+1.
- A change to an endpoint changes `docs/api.md` in the same PR.
