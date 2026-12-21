# frozen_string_literal: true

class MembershipSerializer < Blueprinter::Base
  identifier :id

  fields :kind, :approved

  view :with_account do
    association :account, blueprint: AccountSerializer
  end
end
