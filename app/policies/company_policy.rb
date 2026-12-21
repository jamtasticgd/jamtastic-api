# frozen_string_literal: true

class CompanyPolicy < ApplicationPolicy
  def create?
    admin?
  end
end
