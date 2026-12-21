# frozen_string_literal: true

class SkillSerializer < Blueprinter::Base
  field(:code, &:id)
  field :name
end
