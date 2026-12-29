# frozen_string_literal: true

Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc, :key,
  /\Aq\z/ # admin searches, which can hold a name or an email
]
