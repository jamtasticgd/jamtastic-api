# frozen_string_literal: true

require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false

  config.assume_ssl = true
  config.force_ssl = true
  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  config.log_tags = [:request_id]
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")
  config.silence_healthcheck_path = "/up"
  config.active_support.report_deprecations = false

  config.cache_store = :solid_cache_store
  config.solid_queue.logger = config.logger

  config.action_mailer.default_url_options = { host: ENV.fetch("APP_HOST", "api.jamtastic.org"), protocol: "https" }
  config.action_mailer.delivery_method = :smtp
  config.action_mailer.smtp_settings = {
    address: ENV.fetch("EMAIL_ADDRESS", nil),
    port: ENV.fetch("EMAIL_PORT", nil),
    user_name: ENV.fetch("EMAIL_USER_NAME", nil),
    password: ENV.fetch("EMAIL_PASSWORD", nil),
    authentication: ENV.fetch("EMAIL_AUTHENTICATION", nil),
    enable_starttls_auto: ENV.fetch("EMAIL_AUTO_STARTTLS", nil)
  }

  config.i18n.fallbacks = true

  config.active_record.dump_schema_after_migration = false
  config.active_record.attributes_for_inspect = [:id]
end
