# frozen_string_literal: true

module RodauthTranslatedMessages
  private

  def invalid_previous_password_message
    I18n.t("rodauth.invalid_current_password_message")
  end

  def login_does_not_meet_requirements_message
    login_requirement_message || I18n.t("rodauth.login_does_not_meet_requirements_message")
  end

  def login_too_short_message
    I18n.t("rodauth.login_too_short_message", login_minimum_length:)
  end

  def login_too_long_message
    I18n.t("rodauth.login_too_long_message", login_maximum_length:)
  end

  def login_too_many_bytes_message
    I18n.t("rodauth.login_too_many_bytes_message", login_maximum_bytes:)
  end

  def password_too_short_message
    I18n.t("rodauth.password_too_short_message", password_minimum_length:)
  end

  def password_does_not_meet_requirements_message
    I18n.t("rodauth.password_does_not_meet_requirements_message")
  end
end
