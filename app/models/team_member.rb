# frozen_string_literal: true

class TeamMember < ApplicationRecord
  enum :kind, TeamMemberKind.ids.index_by(&:to_sym), validate: true

  belongs_to :team
  belongs_to :account

  validates :approved, inclusion: { in: [true, false] }

  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }
  scope :by_account, ->(account) { where(account:) }
end
