# frozen_string_literal: true

require Rails.root.join("lib/jamtastic/cors_origins").to_s

cors_origins = ENV.fetch("CORS_ORIGINS") do
  Rails.env.local? ? "http://localhost:5173" : raise(KeyError, "CORS_ORIGINS")
end

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*Jamtastic::CorsOrigins.parse(cors_origins))
    resource "*", headers: :any, methods: [:get, :post, :patch, :put, :delete, :options], expose: ["Authorization"]
  end
end
