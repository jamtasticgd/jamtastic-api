# frozen_string_literal: true

class TeamPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    true
  end

  def create?
    logged_in?
  end

  def update?
    record.owned_by?(account)
  end

  def destroy?
    record.owned_by?(account)
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
