# frozen_string_literal: true

class SkillsController < ApplicationController
  def index
    authorize Skill

    render json: { skills: SkillSerializer.render_as_hash(Skill.all.to_a) }
  end
end
