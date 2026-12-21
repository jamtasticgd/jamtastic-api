# Contributing to Jamtastic API

Thanks for helping! The short version:

1. Fork the repository and run `bin/setup` (Ruby 4.0, PostgreSQL 17).
2. Read `CLAUDE.md`: it describes the architecture (actions, Pundit policies, serializers, dictionaries) and the conventions the RuboCop cops in `lib/rubocop/cop/jamtastic/` enforce. Each folder with its own rules has a `CLAUDE.md` too.
3. Changing an endpoint? Update `docs/api.md` in the same pull request; the frontend is built against it.
4. Before opening a pull request, run:

   ```bash
   bundle exec rubocop
   bundle exec parallel_rspec
   bundle exec brakeman
   ```

5. Open the pull request against `main` describing what changed and why. CI runs the same checks.
