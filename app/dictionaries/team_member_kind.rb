# frozen_string_literal: true

class TeamMemberKind < Dictionary
  self.data = [
    { id: "admin" },
    { id: "member" }
  ]

  enum_accessor :id
end
