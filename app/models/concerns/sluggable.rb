# frozen_string_literal: true

# Gives a record a `slug` for its URL, made from its name when it's created ("Jam de Verão" => "jam-de-verao").
# Renaming the record keeps the slug, so links that were already shared still work. A slug that is taken gets a
# number ("jam-de-verao-2"). Including models say where a slug must be unique in `slug_scope`.
module Sluggable
  extend ActiveSupport::Concern

  MAX_LENGTH = 80
  # The frontend's pages for creating a jam or a team end in `/new`.
  RESERVED = "new"

  included do
    before_validation :generate_slug, on: :create
  end

  # Saves the record, picking another slug if someone else takes it between the check and the insert.
  def save_with_unique_slug(attempts: 3)
    save
  rescue ActiveRecord::RecordNotUnique
    (attempts -= 1).positive? ? retry : raise
  end

  private

  def generate_slug
    base = name.to_s.parameterize.first(MAX_LENGTH).delete_suffix("-").presence || model_name.element
    prefix = "#{self.class.sanitize_sql_like(base)}%"
    taken = slug_scope.where(self.class.arel_table[:slug].matches(prefix)).pluck(:slug).push(RESERVED).to_set

    numbered = (2..).lazy.map { |number| "#{base}-#{number}" }
    self.slug = taken.include?(base) ? numbered.find { |slug| taken.exclude?(slug) } : base
  end
end
