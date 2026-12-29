# frozen_string_literal: true

class TeamSerializer < Blueprinter::Base
  identifier :id

  fields :slug, :name, :description, :approve_new_members, :closed, :skills, :members_count, :created_at

  association :event, blueprint: EventSerializer, view: :reference
  association :owner, blueprint: AccountSerializer

  view :with_membership do
    field :membership do |team, options|
      membership = options[:account] && team.team_members.find { |member| member.account_id == options[:account].id }
      membership && MembershipSerializer.render_as_hash(membership)
    end
  end

  view :detail do
    include_view :with_membership

    association :members, blueprint: MembershipSerializer, view: :with_account do |team|
      team.team_members.select(&:approved?).sort_by { |member| [member.admin? ? 0 : 1, member.created_at] }
    end

    association :pending_members, blueprint: MembershipSerializer, view: :with_account,
                                  if: ->(_, team, options) { team.owned_by?(options[:account]) } do |team|
      team.team_members.reject(&:approved?).sort_by(&:created_at)
    end
  end

  view :reference do
    excludes :slug, :description, :approve_new_members, :closed, :skills, :members_count, :created_at, :owner
  end

  view :admin do
    association :owner, blueprint: AccountSerializer, view: :contact
  end

  view :admin_detail do
    include_view :admin

    association :members, blueprint: MembershipSerializer, view: :with_contact do |team|
      team.team_members.sort_by { |member| [member.admin? ? 0 : 1, member.approved? ? 0 : 1, member.created_at] }
    end
  end
end
