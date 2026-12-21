# frozen_string_literal: true

require "rails_helper"

RSpec.describe Jamtastic::CorsOrigins do
  describe ".parse" do
    let(:origins) { described_class.parse("https://jamtastic.org, ,https://deploy-preview-*--jamtastic-teams.netlify.app,") }
    let(:pattern) { origins.last }

    context "when an origin has no wildcard" do
      it "keeps it as written and drops blank entries" do
        expect(origins.size).to eq(2)
      end
    end

    context "when an origin has a wildcard" do
      it "matches a deploy preview" do
        expect(pattern).to match("https://deploy-preview-45--jamtastic-teams.netlify.app")
      end

      it "doesn't match another Netlify site" do
        expect(pattern).not_to match("https://deploy-preview-45--evil-site.netlify.app")
      end

      it "doesn't match across dots" do
        expect(pattern).not_to match("https://deploy-preview-1.evil.com--jamtastic-teams.netlify.app")
      end

      it "doesn't match a longer origin" do
        expect(pattern).not_to match("https://deploy-preview-1--jamtastic-teams.netlify.app.evil.com")
      end

      it "doesn't match another port" do
        expect(pattern).not_to match("https://deploy-preview-1--jamtastic-teams.netlify.app:8443")
      end
    end

    context "when a wildcard origin has no scheme" do
      it "raises" do
        expect { described_class.parse("*.netlify.app") }.to raise_error(ArgumentError, /http/)
      end
    end

    context "when the origin is a lone wildcard" do
      it "keeps it for rack-cors" do
        expect(described_class.parse("*")).to eq(["*"])
      end
    end
  end
end
