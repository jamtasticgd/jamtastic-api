# frozen_string_literal: true

require "sequel/core"

class RodauthMain < Rodauth::Rails::Auth
  configure do
    enable :json, :jwt, :jwt_refresh, :create_account, :verify_account, :login, :logout,
           :reset_password, :change_password

    db Sequel.postgres(extensions: :activerecord_connection, keep_reference: false)
    convert_token_id_to_integer? { Account.columns_hash["id"].type == :integer }

    domain { rails_url_options.fetch(:host) }
    prefix "/auth"

    rails_controller { RodauthController }

    only_json? true
    jwt_secret { hmac_secret }
    expired_jwt_access_token_status 401
    allow_refresh_with_expired_jwt_access_token? true
    already_logged_in { nil }

    account_status_column :status
    account_password_hash_column :password_hash
    verify_account_set_password? false

    login_param "email"
    new_password_param "new_password"
    require_password_confirmation? false
    require_login_confirmation? false

    password_minimum_length 8
    password_maximum_bytes 72
    password_hash_cost { Rails.env.test? ? BCrypt::Engine::MIN_COST : BCrypt::Engine::DEFAULT_COST }

    auth_class_eval { include RodauthTranslatedMessages, RodauthSignup, RodauthFrontendLinks }

    before_create_account { validate_signup }
    after_create_account { create_signup_records }

    before_reset_password_request_route do
      reset_password_email_sent_response if request.post? && !send(:_account_from_login, login_param_value)
    end

    send_email do |email|
      ActiveRecord.after_all_transactions_commit { email.deliver_later }
    end

    create_verify_account_email do
      RodauthMailer.verify_account(self.class.configuration_name, account_id, verify_account_email_link)
    end
    create_reset_password_email do
      RodauthMailer.reset_password(self.class.configuration_name, account_id, reset_password_email_link)
    end

    translate do |key, default|
      I18n.t("rodauth.#{key}", default: nil) || default
    end

    email_from { Rails.configuration.x.email_from }
  end
end
