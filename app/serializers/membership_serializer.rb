# frozen_string_literal: true

class MembershipSerializer < Blueprinter::Base
  identifier :id

  fields :kind, :approved

  view :with_account do
    association :account, blueprint: AccountSerializer
  end

  view :with_contact do
    field :created_at
    association :account, blueprint: AccountSerializer, view: :contact
  end

  view :with_team do
    field :created_at
    association :team, blueprint: TeamSerializer, view: :reference
  end
end
