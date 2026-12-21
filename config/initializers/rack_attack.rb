# frozen_string_literal: true

Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

class Rack::Attack
  AUTH_PATHS = ["/auth/login", "/auth/create-account", "/auth/reset-password-request",
                "/auth/verify-account-resend"].freeze

  def self.auth_request?(request)
    request.post? && AUTH_PATHS.include?(request.path)
  end

  def self.email_param(request)
    body = request.body.read
    request.body.rewind
    payload = JSON.parse(body)
    payload["email"].to_s.downcase.strip.presence if payload.is_a?(Hash)
  rescue JSON::ParserError
    nil
  end

  throttle("auth/ip", limit: 10, period: 1.minute) do |request|
    request.ip if auth_request?(request)
  end

  throttle("auth/email", limit: 5, period: 1.minute) do |request|
    email_param(request) if auth_request?(request)
  end

  self.throttled_responder = lambda do |_request|
    [429, { "content-type" => "application/json" }, [{ error: I18n.t("rack_attack.throttled") }.to_json]]
  end
end
