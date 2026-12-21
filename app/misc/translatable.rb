# frozen_string_literal: true

# Lazy `t(".key")` for classes that aren't Rails templates (actions, services, policies, controllers).
# A key that starts with a dot resolves against the path of the file that calls `t`, the same way
# Rails resolves it for ERB templates:
#
#   # app/actions/team_members/join.rb
#   t(".already_a_member") #=> I18n.t("actions.team_members.join.already_a_member")
#
# Keys live in `config/locales/` under that scope. A missing key raises where
# `config.i18n.raise_on_missing_translations` is on (development and test).
module Translatable
  SCOPES = Concurrent::Map.new

  def self.scope_for(path)
    SCOPES.compute_if_absent(path) do
      Pathname.new(path).relative_path_from(Rails.root.join("app")).sub_ext("").to_s.tr("/", ".")
    end
  end

  def t(key, **)
    key = "#{Translatable.scope_for(caller_locations(1, 1).first.path)}#{key}" if key.start_with?(".")
    I18n.t(key, **, raise: Rails.application.config.i18n.raise_on_missing_translations || false)
  end
end
