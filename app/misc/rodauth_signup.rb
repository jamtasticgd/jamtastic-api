# frozen_string_literal: true

module RodauthSignup
  private

  def validate_signup
    throw_error_status(422, "name", I18n.t("rodauth.name_blank_message")) if param("name").blank?
    throw_error_status(422, "skills", I18n.t("rodauth.invalid_skills_message")) unless signup_skills
    throw_error_status(422, "telegram", I18n.t("rodauth.telegram_too_long_message")) if param("telegram").length > 64
    throw_error_status(422, "language", I18n.t("rodauth.invalid_language_message")) unless signup_language

    account[:name] = param("name").strip
    account[:telegram] = param_or_nil("telegram")&.strip
    account[:language] = signup_language.id
  end

  def create_signup_records
    Accounts::UpdateSkills.call!(account: Account.find(account_id), skills: signup_skills)
  end

  def signup_language
    Language.find_by(id: param_or_nil("language") || I18n.default_locale.to_s)
  end

  def signup_skills
    skills = raw_param("skills") || []
    skills if skills.is_a?(Array) && skills.all? { |skill| Skill.find_by(id: skill) }
  end
end
