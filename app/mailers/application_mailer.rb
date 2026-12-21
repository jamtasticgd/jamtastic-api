# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: -> { Rails.configuration.x.email_from }
  layout "mailer"

  self.delivery_job = MailDeliveryJob
end
