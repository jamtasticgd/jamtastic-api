# frozen_string_literal: true

class Skill < Dictionary
  self.data = [
    { id: "art" },
    { id: "audio" },
    { id: "code" },
    { id: "game_design" },
    { id: "writing" }
  ]

  enum_accessor :id

  def name
    I18n.t("dictionaries.skill.#{id}")
  end
end
