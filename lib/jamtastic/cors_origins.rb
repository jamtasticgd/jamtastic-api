# frozen_string_literal: true

module Jamtastic
  # Turns a comma-separated CORS_ORIGINS value into rack-cors origins. A `*`
  # matches one segment of a host name, so
  # `https://deploy-preview-*--jamtastic-teams.netlify.app` allows every
  # Netlify deploy preview and nothing else.
  module CorsOrigins
    SEGMENT = "[a-z0-9-]+"

    def self.parse(value)
      value.split(",").map(&:strip).reject(&:empty?).map do |origin|
        next origin unless origin.include?("*")

        Regexp.new("\\A#{Regexp.escape(origin).gsub("\\*", SEGMENT)}\\z")
      end
    end
  end
end
