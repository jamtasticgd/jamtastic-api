# frozen_string_literal: true

class AccountSerializer < Blueprinter::Base
  identifier :id

  fields :name

  view :private do
    fields :email, :telegram, :language, :skills, :admin
  end
end
