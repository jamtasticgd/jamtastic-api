# frozen_string_literal: true

module RodauthHelper
  JSON_HEADERS = { "Content-Type" => "application/json", "Accept" => "application/json" }.freeze

  def login_as(account, password: "password")
    post "/auth/login", params: { email: account.email, password: }.to_json, headers: JSON_HEADERS
    JSON_HEADERS.merge("Authorization" => "Bearer #{response.parsed_body.fetch("access_token")}")
  end

  def json_headers
    JSON_HEADERS
  end
end
