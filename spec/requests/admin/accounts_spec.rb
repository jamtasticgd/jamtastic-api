# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin accounts" do
  let_it_be(:admin) { create(:account, :admin, name: "Admin", created_at: 2.days.ago) }
  let_it_be(:ana, refind: true) do
    create(:account, name: "Ana Souza", email: "ana@example.com", telegram: "ana_jam", created_at: 1.day.ago)
      .tap { |account| create(:known_skill, account:, skill: "art") }
  end

  describe "GET /admin/accounts" do
    context "when an admin lists them" do
      it "returns every account newest first with its contact details" do
        headers = login_as(admin)

        get "/admin/accounts", headers: headers

        expect(response.parsed_body["accounts"].map { |account| account.slice("email", "telegram", "skills") })
          .to eq([{ "email" => "ana@example.com", "telegram" => "ana_jam", "skills" => ["art"] },
                  { "email" => admin.email, "telegram" => nil, "skills" => [] }])
      end

      it "returns the page details" do
        headers = login_as(admin)

        get "/admin/accounts", headers: headers

        expect(response.parsed_body["meta"]).to eq("page" => 1, "per_page" => 50, "total" => 2)
      end
    end

    context "when an admin searches" do
      it "returns the accounts whose name or email match" do
        headers = login_as(admin)

        get "/admin/accounts", params: { q: "SOUZA" }, headers: headers

        expect(response.parsed_body["accounts"].pluck("id")).to eq([ana.id])
      end
    end

    context "when an admin asks for a page past the last" do
      it "returns no accounts" do
        headers = login_as(admin)

        get "/admin/accounts", params: { page: 2 }, headers: headers

        expect(response.parsed_body["accounts"]).to eq([])
      end
    end

    context "when an admin asks for a page beyond any offset" do
      it "returns no accounts" do
        headers = login_as(admin)

        get "/admin/accounts", params: { page: "99999999999999999999" }, headers: headers

        expect(response.parsed_body["accounts"]).to eq([])
      end
    end

    context "when an admin sends a search that isn't text" do
      it "returns every account" do
        headers = login_as(admin)

        get "/admin/accounts?q[a]=b&page[]=1", headers: headers

        expect(response.parsed_body["meta"]["total"]).to eq(2)
      end
    end

    context "when an admin searches with a null byte" do
      it "ignores the null byte" do
        headers = login_as(admin)

        get "/admin/accounts?q=sou%00za", headers: headers

        expect(response.parsed_body["accounts"].pluck("id")).to eq([ana.id])
      end
    end

    context "when an account that isn't admin lists them" do
      it "returns forbidden" do
        headers = login_as(ana)

        get "/admin/accounts", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when not logged in" do
      it "returns unauthorized" do
        get "/admin/accounts", headers: json_headers

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /admin/accounts/:id" do
    let_it_be(:team) { create(:team, :with_event, :with_owner, name: "Pixel Pirates") }

    before_all { create(:team_member, :pending, team:, account: ana) }

    context "when an admin asks" do
      it "returns the account with its memberships" do
        headers = login_as(admin)

        get "/admin/accounts/#{ana.id}", headers: headers

        memberships = response.parsed_body.dig("account", "memberships")

        expect(memberships.map { |membership| membership.slice("approved", "team") })
          .to match([{ "approved" => false, "team" => a_hash_including("id" => team.id, "name" => "Pixel Pirates") }])
      end

      it "returns the jam of each team" do
        create(:team_member, team: create(:team, :with_event, :with_owner), account: ana)
        headers = login_as(admin)

        get "/admin/accounts/#{ana.id}", headers: headers

        events = response.parsed_body.dig("account", "memberships").map do |membership|
          membership.dig("team", "event", "id")
        end

        expect(events).to match_array(ana.teams.pluck(:event_id))
      end
    end

    context "when an account that isn't admin asks" do
      it "returns not found" do
        headers = login_as(ana)

        get "/admin/accounts/#{ana.id}", headers: headers

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /admin/accounts/:id" do
    context "when an admin deletes an account" do
      it "deletes it" do
        headers = login_as(admin)

        delete "/admin/accounts/#{ana.id}", headers: headers

        expect(Account.exists?(ana.id)).to be(false)
      end
    end

    context "when an admin deletes another admin" do
      it "returns forbidden" do
        other_admin = create(:account, :admin)
        headers = login_as(admin)

        delete "/admin/accounts/#{other_admin.id}", headers: headers

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when an account that isn't admin deletes one" do
      it "keeps the account" do
        headers = login_as(ana)

        delete "/admin/accounts/#{admin.id}", headers: headers

        expect(Account.exists?(admin.id)).to be(true)
      end
    end
  end
end
