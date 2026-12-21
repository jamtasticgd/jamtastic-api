# frozen_string_literal: true

source "https://rubygems.org", cooldown: 3

ruby File.read(".ruby-version").chomp

gem "active_hash", "~> 4.1"
gem "bcrypt", "~> 3.1", require: false
gem "blueprinter", "~> 1.3"
gem "bootsnap", require: false
gem "interactor"
gem "jwt", require: false
gem "newrelic_rpm", "~> 10.9"
gem "pg", "~> 1.7"
gem "puma", "~> 8.1"
gem "pundit", "~> 2.3"
gem "rack-attack"
gem "rack-cors"
gem "rails", "~> 8.1"
gem "rodauth-rails", "~> 2.2"
gem "sentry-rails", "~> 7.3"
gem "sequel-activerecord_connection", "~> 2.0", require: false
gem "solid_cable"
gem "solid_cache"
gem "solid_queue"
gem "tilt", "~> 2.10", require: false
gem "tzinfo-data", platforms: [:windows, :jruby]

group :development, :test do
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "dotenv-rails", "~> 3.2"
  gem "factory_bot_rails", "~> 6.5"
  gem "faker", "~> 3.8"
  gem "parallel_tests"
  gem "prosopite"
  gem "rspec-rails", "~> 8.1"
  gem "rubocop", require: false
  gem "rubocop-performance", require: false
  gem "rubocop-rails", require: false
end

group :development do
  gem "dockerfile-rails", ">= 1.4"
  gem "letter_opener_web"
end

group :test do
  gem "simplecov", require: false
  gem "test-prof"
end
