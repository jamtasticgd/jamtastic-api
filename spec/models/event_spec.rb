# frozen_string_literal: true

require "rails_helper"

RSpec.describe Event do
  describe "validations" do
    context "when it ends when it starts" do
      it "is invalid" do
        time = Time.current

        expect(build(:event, starts_at: time, ends_at: time)).to be_invalid
      end
    end

    context "when its itch.io link isn't a jam" do
      it "is invalid" do
        expect(build(:event, itch_io_url: "https://itch.io/games")).to be_invalid
      end
    end

    context "when another event has the same itch.io jam" do
      it "is invalid" do
        create(:event, itch_io_url: "https://itch.io/jam/jam-and-friends")

        expect(build(:event, itch_io_url: "https://itch.io/jam/jam-and-friends/entries")).to be_invalid
      end
    end
  end

  describe "#itch_io_url" do
    context "when it links to a page inside a jam" do
      it "keeps the jam's own link" do
        expect(build(:event, itch_io_url: "https://itch.io/jam/Jam-And-Friends/rate/1").itch_io_url)
          .to eq("https://itch.io/jam/jam-and-friends")
      end
    end

    context "when it's blank" do
      it "is nil" do
        expect(build(:event, itch_io_url: " ").itch_io_url).to be_nil
      end
    end
  end

  describe "#ended?" do
    context "when it ended" do
      it "is true" do
        expect(build(:event, :past)).to be_ended
      end
    end

    context "when it's running" do
      it "is false" do
        expect(build(:event)).not_to be_ended
      end
    end
  end

  describe "#teams_count" do
    context "when a team is created and then deleted" do
      it "follows the number of teams" do
        event = create(:event)
        team = create(:team, event:)

        expect { team.destroy! }.to change { event.reload.teams_count }.from(1).to(0)
      end
    end
  end
end
