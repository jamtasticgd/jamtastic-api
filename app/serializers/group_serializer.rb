# frozen_string_literal: true

class GroupSerializer < Blueprinter::Base
  fields :name, :member_count, :updated_at
end
