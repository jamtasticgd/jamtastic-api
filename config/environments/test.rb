# frozen_string_literal: true

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = ENV["CI"].present?
  config.public_file_server.headers = { "cache-control" => "public, max-age=3600" }

  config.consider_all_requests_local = true
  config.cache_store = :null_store
  config.action_dispatch.show_exceptions = :rescuable

  config.action_mailer.delivery_method = :test
  config.action_mailer.default_url_options = { host: "localhost", port: 3000 }

  config.active_job.queue_adapter = :test

  config.log_level = ENV.fetch("LOG_LEVEL", "warn")
  config.active_support.deprecation = :stderr

  config.i18n.raise_on_missing_translations = true
end
