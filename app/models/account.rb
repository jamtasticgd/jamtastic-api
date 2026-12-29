# frozen_string_literal: true

class Account < ApplicationRecord
  include Rodauth::Rails.model

  enum :status, { unverified: 1, verified: 2, closed: 3 }

  has_many :team_members, dependent: :destroy
  has_many :teams, through: :team_members
  has_many :known_skills, dependent: :destroy, autosave: true

  validates :name, presence: true, if: -> { new_record? || will_save_change_to_name? }
  validates :telegram, length: { maximum: 64 }
  validates :language, inclusion: { in: Language.ids }

  scope :matching, lambda { |text|
    pattern = "%#{sanitize_sql_like(text)}%"
    where(arel_table[:email].matches(pattern)).or(where(arel_table[:name].matches(pattern)))
  }

  def skills
    known_skills.map(&:skill)
  end
end
