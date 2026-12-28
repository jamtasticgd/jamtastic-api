# Locale files

Locale files follow the key namespace: a top-level key gets `config/locales/<key>.<locale>.yml` (`activerecord`, `actions`, `controllers`, `dictionaries`, `rodauth`…). `pt-BR.yml` and `es.yml` hold only the Rails defaults (`date`, `number`, `errors`…). `t(".key")` in actions, controllers and policies resolves against the file's path under `app/` (`Translatable`), e.g. `actions.team_members.join.already_a_member`.

Every text exists in every language of `config.i18n.available_locales`: `pt-BR` (the default), `en` and `es` (neutral Latin American Spanish, with "tú"). Add a key to all of them at once; `spec/config/locales_spec.rb` fails when one is missing. English uses the defaults that ship with Rails, so there is no `en.yml`.
