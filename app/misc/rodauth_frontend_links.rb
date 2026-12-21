# frozen_string_literal: true

module RodauthFrontendLinks
  def verify_account_email_link
    frontend_link("verify-account", verify_account_key_value)
  end

  def reset_password_email_link
    frontend_link("reset-password", reset_password_key_value)
  end

  private

  def frontend_link(path, key)
    "#{Rails.configuration.x.frontend_url}/#{path}?#{{ key: token_param_value(key) }.to_query}"
  end
end
