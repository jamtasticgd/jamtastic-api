# frozen_string_literal: true

# Updates a community group's member count.
#
# @!attribute [r] group
#   @return [Group] the group, e.g. `telegram`
# @!attribute [r] params
#   @return [Hash] `member_count`
#
# @example
#   result = Groups::Update.call(group:, params: { member_count: 330 })
#   result.success? #=> true
#   result.group.member_count #=> 330
module Groups
  class Update
    include ApplicationInteractor

    attributes :group, :params

    def call
      fail!(record: group) unless group.update(params)

      success(group:)
    end
  end
end
