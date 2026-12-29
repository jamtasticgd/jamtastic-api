# frozen_string_literal: true

module Admin
  class AccountPolicy < ApplicationPolicy
    def destroy?
      admin? && !record.admin?
    end
  end
end
