# Specs

## Running
- Run specs with `bundle exec parallel_rspec`, not plain `bundle exec rspec`: one process per CPU. Pass files or folders (`bundle exec parallel_rspec spec/requests`); for one example use RSpec's filter: `-o '-e "description of the example"'`.
- First run `bin/rails parallel:create parallel:load_schema` to create the `jamtastic_test<N>` databases; `parallel:prepare` refreshes them after migrations.
- RSpec type is inferred from the directory (`spec/requests` → `:request`).
- Prosopite fails a spec that runs the same query from the same place more than once (an N+1). Fix it with `includes`/`preload` where the records are loaded. A spec that has to run an N+1 on purpose opts out with `prosopite: false`.
- Logs are at `warn` in tests; `LOG_LEVEL=debug` writes every query to `log/test.log`.

## Conventions
- Request specs log in with `headers = login_as(account)` (`spec/support/rodauth_helper.rb`), which posts to `/auth/login` and returns JSON headers with the bearer token; pass them to every request. Anonymous requests pass `json_headers`. Factory accounts have the password `"password"`.
- Factories: `build(:model)` for in-memory objects, `create(:model)` to persist. A factory creates no related record by default: each association lives in a `with_<association>` trait (`create(:team, :with_owner, owner:)`) (`Jamtastic/FactoryAssociationInTrait`).
- No comments in spec files, and no `def` helper methods inside them: set up data with `let_it_be` / `before_all` / `let` / `before`, and put reusable helpers in a module under `spec/support/`.
- Records a whole file shares are created once with test-prof's `let_it_be(:name, refind: true) { create(...) }` and `before_all`; keep `let`/`before` for what a context overrides, for `login_as` and stubs.
- Conditions live in `context`s, expectations live in `it`s:
  - One condition per context; nest contexts when a case needs two.
  - `it` only says what is expected (`it "returns forbidden"`), never under what condition.
  - A `describe` or `context` holds either `context`s or `it`s, never both.
