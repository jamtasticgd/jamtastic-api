# frozen_string_literal: true

class AccountPolicy < ApplicationPolicy
  def show?
    record == account
  end

  def update?
    record == account
  end
end
