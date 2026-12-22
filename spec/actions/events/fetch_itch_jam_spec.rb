# frozen_string_literal: true

require "rails_helper"

RSpec.describe Events::FetchItchJam do
  describe ".call" do
    context "when the link isn't an itch.io jam" do
      it "fails with a message" do
        expect(described_class.call(url: "https://example.com/jam/x").error)
          .to eq("Este não é o link de uma jam do itch.io.")
      end
    end

    context "when the page can't be read" do
      before { stub_request(:get, "https://itch.io/jam/gone").to_return(status: 404) }

      it "fails with a message" do
        expect(described_class.call(url: "https://itch.io/jam/gone").error)
          .to start_with("Não foi possível ler esta jam no itch.io.")
      end
    end

    context "when the page has the jam's details" do
      before do
        stub_request(:get, "https://itch.io/jam/jam-and-friends")
          .to_return(body: file_fixture("itch_io/jam.html").read)
      end

      it "returns the jam" do
        expect(described_class.call(url: "https://itch.io/jam/jam-and-friends/entries").itch_jam)
          .to have_attributes(url: "https://itch.io/jam/jam-and-friends", name: "Jam & Friends 2027")
      end
    end
  end
end
