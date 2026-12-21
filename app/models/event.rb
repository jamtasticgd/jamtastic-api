# frozen_string_literal: true

class Event < ApplicationRecord
  has_many :teams, dependent: :restrict_with_error

  validates :name, :starts_at, :ends_at, presence: true
  validate :ends_after_start

  scope :by_relevance, lambda {
    now = Time.current
    state = Arel::Nodes::Case.new.when(arel_table[:ends_at].lteq(now)).then(2)
      .when(arel_table[:starts_at].gt(now)).then(1).else(0)
    upcoming_start = Arel::Nodes::Case.new.when(arel_table[:starts_at].gt(now)).then(arel_table[:starts_at])

    order(state.asc, upcoming_start.asc, arel_table[:starts_at].desc, arel_table[:id].asc)
  }

  def ended?
    ends_at <= Time.current
  end

  private

  def ends_after_start
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, :after_starts_at)
  end
end
