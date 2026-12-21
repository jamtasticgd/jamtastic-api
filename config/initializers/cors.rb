# frozen_string_literal: true

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins(*ENV.fetch("CORS_ORIGINS") {
      Rails.env.local? ? "http://localhost:5173" : raise(KeyError, "CORS_ORIGINS")
    }.split(","))
    resource "*", headers: :any, methods: [:get, :post, :patch, :put, :delete, :options], expose: ["Authorization"]
  end
end
