# frozen_string_literal: true

module Admin
  class ApplicationPolicy < ::ApplicationPolicy
    def index?
      admin?
    end

    def show?
      admin?
    end

    def destroy?
      admin?
    end

    class Scope < ::ApplicationPolicy::Scope
      def resolve
        account&.admin? ? scope.all : scope.none
      end
    end
  end
end
