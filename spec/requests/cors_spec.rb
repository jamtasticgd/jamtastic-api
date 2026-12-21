# frozen_string_literal: true

require "rails_helper"

RSpec.describe "CORS" do
  describe "OPTIONS /skills" do
    context "when the origin is allowed" do
      it "allows it" do
        options "/skills", headers: { "Origin" => "http://localhost:5173", "Access-Control-Request-Method" => "GET" }

        expect(response.headers["access-control-allow-origin"]).to eq("http://localhost:5173")
      end
    end

    context "when the origin isn't allowed" do
      it "doesn't allow it" do
        options "/skills", headers: { "Origin" => "https://evil.example.com", "Access-Control-Request-Method" => "GET" }

        expect(response.headers["access-control-allow-origin"]).to be_nil
      end
    end
  end
end
