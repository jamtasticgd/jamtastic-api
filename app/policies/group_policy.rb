# frozen_string_literal: true

class GroupPolicy < ApplicationPolicy
  def update?
    admin?
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
