# frozen_string_literal: true

# Replaces the skills an account knows. Leaves them as they are when `skills` is `nil`.
#
# @!attribute [r] account
#   @return [Account] the account whose skills change
# @!attribute [r] skills
#   @return [Array<String>, nil] skill codes from {Skill}
#
# @example
#   result = Accounts::UpdateSkills.call(account: current_account, skills: ["code", "art"])
#   result.success? #=> true
#   result.account.skills #=> ["code", "art"]
module Accounts
  class UpdateSkills
    include ApplicationInteractor

    attributes :account, :skills

    def call
      return success(account:) if skills.nil?

      account.known_skills.each(&:mark_for_destruction)
      skills.uniq.each { |skill| account.known_skills.build(skill:) }
      fail!(record: account) unless account.save

      account.known_skills.reset
      success(account:)
    end
  end
end
