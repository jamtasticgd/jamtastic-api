# frozen_string_literal: true

class NeededSkill < ApplicationRecord
  belongs_to :team

  validates :skill, inclusion: { in: ->(_) { Skill.ids } }
end
