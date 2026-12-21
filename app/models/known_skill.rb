# frozen_string_literal: true

class KnownSkill < ApplicationRecord
  belongs_to :account

  validates :skill, inclusion: { in: ->(_) { Skill.ids } }
end
