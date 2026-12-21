# frozen_string_literal: true

module Jamtastic
  # Turns a comma-separated CORS_ORIGINS value into rack-cors origins. A `*`
  # inside an origin matches one segment of a host name, so
  # `https://deploy-preview-*--jamtastic-teams.netlify.app` allows every
  # Netlify deploy preview. A lone `*` keeps rack-cors' meaning: any origin.
  module CorsOrigins
    SEGMENT = "[a-z0-9-]+"

    def self.parse(value)
      value.split(",").map(&:strip).reject(&:empty?).map do |origin|
        next origin if origin == "*" || origin.exclude?("*")
        raise ArgumentError, "CORS origin #{origin} needs http:// or https://" unless origin.match?(%r{\Ahttps?://})

        Regexp.new("\\A#{Regexp.escape(origin).gsub("\\*", SEGMENT)}\\z")
      end
    end
  end
end
