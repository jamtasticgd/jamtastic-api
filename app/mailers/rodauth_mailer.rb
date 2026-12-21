# frozen_string_literal: true

class RodauthMailer < ApplicationMailer
  default to: -> { @rodauth.email_to }, from: -> { @rodauth.email_from }

  def verify_account(name, account_id, link)
    @rodauth = rodauth(name, account_id)
    @account = @rodauth.rails_account
    return unless @account

    @link = link

    mail subject: @rodauth.email_subject_prefix + @rodauth.verify_account_email_subject
  end

  def reset_password(name, account_id, link)
    @rodauth = rodauth(name, account_id)
    @account = @rodauth.rails_account
    return unless @account

    @link = link

    mail subject: @rodauth.email_subject_prefix + @rodauth.reset_password_email_subject
  end

  private

  def rodauth(name, account_id)
    instance = RodauthApp.rodauth(name).allocate
    instance.account_from_id(account_id)
    instance
  end
end
