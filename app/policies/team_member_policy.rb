# frozen_string_literal: true

class TeamMemberPolicy < ApplicationPolicy
  def create?
    logged_in?
  end

  def destroy?
    return false if record.admin?

    record.team.owned_by?(account) || record.account_id == account&.id
  end

  def approve?
    record.team.owned_by?(account)
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
