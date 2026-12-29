# frozen_string_literal: true

class Team < ApplicationRecord
  include Sluggable

  belongs_to :event, counter_cache: true
  has_many :needed_skills, dependent: :destroy, autosave: true
  has_many :team_members, dependent: :destroy
  has_many :accounts, through: :team_members
  has_one :owner_membership, -> { admin }, class_name: "TeamMember", inverse_of: :team, dependent: nil

  validates :name, :description, presence: true
  validates :approve_new_members, :closed, inclusion: { in: [true, false] }

  scope :by_event, ->(event) { where(event:) }
  scope :matching, ->(text) { where(arel_table[:name].matches("%#{sanitize_sql_like(text)}%")) }
  scope :by_owner, ->(account) { where(id: TeamMember.admin.by_account(account).select(:team_id)) }
  scope :by_member, ->(account) { where(id: TeamMember.by_account(account).select(:team_id)) }

  def owner
    owner_membership&.account
  end

  def owned_by?(account)
    account.present? && owner_membership&.account_id == account.id
  end

  def skills
    needed_skills.map(&:skill)
  end

  def members_count
    team_members.count(&:approved?)
  end

  private

  def slug_scope
    self.class.by_event(event)
  end
end
