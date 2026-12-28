# frozen_string_literal: true

require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_cable/engine"

require_relative "../lib/jamtastic/request_locale"

Bundler.require(*Rails.groups)

module Jamtastic
  class Application < Rails::Application
    config.load_defaults 8.1

    # lib/jamtastic holds code that runs at boot; require it explicitly.
    config.autoload_lib(ignore: ["assets", "jamtastic", "rubocop", "tasks"])

    config.i18n.available_locales = [:"pt-BR", :en, :es]
    config.i18n.default_locale = :"pt-BR"
    config.i18n.load_path += Rails.root.glob("config/locales/**/*.yml")

    config.active_job.queue_adapter = :solid_queue

    config.api_only = true

    config.middleware.use Jamtastic::RequestLocale

    config.x.frontend_url = ENV.fetch("FRONTEND_URL") { Rails.env.local? ? "http://localhost:5173" : raise(KeyError, "FRONTEND_URL") }
    config.x.email_from = ENV.fetch("EMAIL_FROM", "noreply@jamtastic.org")
  end
end
