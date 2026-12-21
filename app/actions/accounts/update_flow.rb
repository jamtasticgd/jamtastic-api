# frozen_string_literal: true

module Accounts
  class UpdateFlow
    include ApplicationOrganizer

    transactional

    organize Accounts::Update, Accounts::UpdateSkills
  end
end
