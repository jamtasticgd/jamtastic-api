# frozen_string_literal: true

class Event < ApplicationRecord
  include Sluggable

  has_many :teams, dependent: :restrict_with_error

  normalizes :itch_io_url, with: ->(url) { url.strip.presence&.then { |value| ItchIO::JamPage.canonical_url(value) || value } }

  validates :name, :starts_at, :ends_at, presence: true
  validates :itch_io_url, uniqueness: true, allow_nil: true
  validate :ends_after_start
  validate :itch_io_url_points_to_a_jam

  scope :by_slug_or_id, ->(value) { where(slug: value).or(where(id: value)) }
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

  def slug_scope
    self.class.all
  end

  def ends_after_start
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, :after_starts_at)
  end

  def itch_io_url_points_to_a_jam
    return if itch_io_url.nil? || ItchIO::JamPage.canonical_url(itch_io_url) == itch_io_url

    errors.add(:itch_io_url, :not_an_itch_io_jam)
  end
end
