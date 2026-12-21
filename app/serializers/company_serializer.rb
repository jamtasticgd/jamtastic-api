# frozen_string_literal: true

class CompanySerializer < Blueprinter::Base
  identifier :id

  fields :name, :email, :facebook, :twitter, :url, :logo, :created_at
end
