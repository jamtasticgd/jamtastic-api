# frozen_string_literal: true

require "net/smtp"

class MailDeliveryJob < ActionMailer::MailDeliveryJob
  self.log_arguments = false

  retry_on Net::SMTPAuthenticationError, Net::SMTPServerBusy, Net::SMTPUnknownError, Timeout::Error, IOError,
           SocketError, SystemCallError, wait: :polynomially_longer, attempts: 8
end
