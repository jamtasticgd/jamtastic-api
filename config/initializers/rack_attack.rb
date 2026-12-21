# frozen_string_literal: true

Rack::Attack.cache.store = Rails.cache

class Rack::Attack
  EMAIL_PATHS = ["/auth/login", "/auth/create-account", "/auth/reset-password-request",
                 "/auth/verify-account-resend"].freeze
  AUTH_PATHS = (EMAIL_PATHS + ["/auth/verify-account", "/auth/jwt-refresh", "/auth/reset-password",
                               "/auth/change-password"]).freeze

  def self.auth_request?(request, paths = AUTH_PATHS)
    request.post? && paths.include?(request.path)
  end

  def self.email_param(request)
    body = request.body.read
    request.body.rewind
    payload = JSON.parse(body)
    payload["email"].to_s.downcase.strip.presence if payload.is_a?(Hash)
  rescue JSON::ParserError
    nil
  end

  throttle("auth/ip", limit: 20, period: 1.minute) do |request|
    request.ip if auth_request?(request)
  end

  throttle("auth/email-ip", limit: 5, period: 1.minute) do |request|
    email = email_param(request) if auth_request?(request, EMAIL_PATHS)
    "#{email}:#{request.ip}" if email
  end

  throttle("auth/email", limit: 30, period: 1.hour) do |request|
    email_param(request) if auth_request?(request, EMAIL_PATHS)
  end

  self.throttled_responder = lambda do |_request|
    [429, { "content-type" => "application/json" }, [{ error: I18n.t("rack_attack.throttled") }.to_json]]
  end
end
