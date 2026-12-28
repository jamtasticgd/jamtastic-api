# frozen_string_literal: true

module Jamtastic
  # Rack middleware that answers a request in the language of its `X-Locale` header, or in the default one
  # when the header is missing or names a language the API doesn't have. It runs before Rack::Attack and
  # Rodauth, which answer before any controller does.
  #
  # `Accept-Language` is ignored on purpose: browsers send it on their own, so it doesn't tell which
  # language the page is in.
  class RequestLocale
    HEADER = "HTTP_X_LOCALE"

    def initialize(app)
      @app = app
    end

    def call(env)
      I18n.with_locale(locale(env[HEADER])) { @app.call(env) }
    end

    private

    def locale(requested)
      I18n.available_locales.find { |available| available.to_s == requested } || I18n.default_locale
    end
  end
end
