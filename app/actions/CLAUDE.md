# Actions (Interactor pattern)

Business logic lives under `app/actions/<domain>/` (e.g. `app/actions/teams/create.rb`) and includes `ApplicationInteractor` (`app/actions/application_interactor.rb`), a thin wrapper around the `interactor` gem:

```ruby
module TeamMembers
  class Approve
    include ApplicationInteractor
    attributes :team_member   # delegates context readers

    def call
      fail!(error: t(".already_approved")) if team_member.approved?   # a message for the client

      team_member.update!(approved: true)
      success(team_member:)   # merges into context
    end
  end
end
```

- Fail with `fail!(record: model)` when a model's validation errors explain it, or `fail!(error: t(".key"))` for one message; `ApplicationController#render_failure` renders both as 422.
- Actions don't call other actions; chain them in a flow (`ApplicationOrganizer`, see `Accounts::UpdateFlow`), `transactional` when a later step failing must undo the earlier ones.
- Each action starts with a YARD header (summary, `@!attribute [r]` per input, `@example` call). Keep it accurate when changing the action, and add one to new actions (`Jamtastic/ActionYardHeader`).
