# frozen_string_literal: true

module Admin
  class GroupsController < ApplicationController
    def index
      authorize [:admin, Group]

      groups = policy_scope([:admin, Group]).order(:name)

      render json: { groups: GroupSerializer.render_as_hash(groups) }
    end
  end
end
