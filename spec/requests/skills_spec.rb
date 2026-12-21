# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Skills" do
  describe "GET /skills" do
    context "when anyone asks" do
      it "lists every skill with its name" do
        get "/skills", headers: json_headers

        expect(response.parsed_body["skills"]).to include({ "code" => "code", "name" => "Programação" })
      end
    end
  end
end
