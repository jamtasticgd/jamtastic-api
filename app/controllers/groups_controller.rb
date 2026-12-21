# frozen_string_literal: true

class GroupsController < ApplicationController
  before_action :require_account

  def update
    group = policy_scope(Group).find_by!(name: params.expect(:name))
    authorize group

    result = Groups::Update.call(group:, params: params.expect(group: [:member_count]))

    if result.success?
      render json: { group: GroupSerializer.render_as_hash(result.group) }
    else
      render_failure(result)
    end
  end
end
