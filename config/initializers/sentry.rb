# frozen_string_literal: true

Sentry.init do |config|
  config.enabled_environments = ["production", "staging"]
end
