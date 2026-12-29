# frozen_string_literal: true

class AccountSerializer < Blueprinter::Base
  identifier :id

  fields :name

  view :private do
    fields :email, :telegram, :language, :skills, :admin
  end

  view :contact do
    fields :email, :telegram
  end

  view :admin do
    include_view :private
    fields :status, :created_at
  end

  view :admin_detail do
    include_view :admin

    association :memberships, blueprint: MembershipSerializer, view: :with_team do |account|
      account.team_members.sort_by(&:created_at)
    end
  end
end
