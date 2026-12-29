# frozen_string_literal: true

module Admin
  class TeamMemberPolicy < ApplicationPolicy
    def destroy?
      admin? && !record.admin?
    end
  end
end
