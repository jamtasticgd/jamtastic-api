# frozen_string_literal: true

class ErrorsSerializer
  SKILL_ATTRIBUTES = [:"needed_skills.skill", :"known_skills.skill", :needed_skills, :known_skills].freeze

  def self.render_as_hash(record)
    { errors: record.errors.map { |error| { field: field(error.attribute), message: error.message } } }
  end

  def self.field(attribute)
    return if attribute == :base
    return "skills" if SKILL_ATTRIBUTES.include?(attribute)

    attribute.to_s
  end
end
