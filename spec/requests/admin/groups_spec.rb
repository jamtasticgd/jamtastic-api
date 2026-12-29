# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin groups" do
  before_all { create(:group, name: "telegram", member_count: 300) }

  describe "GET /admin/groups" do
    context "when an admin lists them" do
      it "returns the groups" do
        headers = login_as(create(:account, :admin))

        get "/admin/groups", headers: headers

        expect(response.parsed_body["groups"].map { |group| group.slice("name", "member_count") })
          .to eq([{ "name" => "telegram", "member_count" => 300 }])
      end
    end

    context "when an account that isn't admin lists them" do
      it "returns forbidden" do
        headers = login_as(create(:account))

        get "/admin/groups", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
