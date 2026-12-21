# Locale files

Locale files follow the key namespace: a top-level key gets `config/locales/<key>.pt-BR.yml` (`activerecord`, `actions`, `controllers`, `dictionaries`, `rodauth`…). `pt-BR.yml` holds only the Rails defaults (`date`, `number`, `errors`…). `t(".key")` in actions, controllers and policies resolves against the file's path under `app/` (`Translatable`), e.g. `actions.team_members.join.already_a_member`.
