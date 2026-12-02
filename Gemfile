source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '4.0.10'

gem 'blueprinter', '~> 1.3'
gem 'bootsnap', '~> 1.16', require: false
gem 'devise', '~> 5.0'
gem 'devise_token_auth', '~> 1.3'
gem 'dry-validation', '~> 1.10'
gem 'newrelic_rpm', '~> 10.9'
gem 'pg', '~> 1.7'
gem 'puma', '~> 8.1'
gem 'rack-cors'
gem 'rails', '~> 8.1'
gem 'sentry-rails', '~> 7.3'
gem 'tzinfo-data', platforms: %i[windows jruby]

group :development, :test do
  gem 'dotenv-rails', '~> 3.2'
  gem 'pry-rails', '~> 0.3'
  gem 'rspec-rails', '~> 8.1'
end

group :development do
  gem 'dockerfile-rails', '>= 1.4'
  gem 'listen', '~> 3.10'
  gem 'rubocop', '~> 1.51', require: false
  gem 'rubocop-factory_bot', require: false
  gem 'rubocop-performance', '~> 1.18', require: false
  gem 'rubocop-rails', '~> 2.19', require: false
  gem 'rubocop-rspec', '~> 3.7', require: false
  gem 'rubocop-rspec_rails', '~> 2.31', require: false
  gem 'web-console', '~> 4.3'
end

group :test do
  gem 'factory_bot_rails', '~> 6.5'
  gem 'faker', '~> 3.8'
  gem 'simplecov', '~> 1.3', require: false
end
