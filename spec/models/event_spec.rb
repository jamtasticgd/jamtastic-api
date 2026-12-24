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

  describe "#slug" do
    context "when it's created" do
      it "is made from the name" do
        expect(create(:event, name: "Jam de Verão 2026!").slug).to eq("jam-de-verao-2026")
      end
    end

    context "when other events have the same name" do
      before_all { create_list(:event, 2, name: "Jam") }

      it "gets the next number" do
        expect(create(:event, name: "Jam").slug).to eq("jam-3")
      end
    end

    context "when the name has no letters or numbers" do
      it "falls back to the kind of record" do
        expect(create(:event, name: "🎮").slug).to eq("event")
      end
    end

    context "when the name is long" do
      it "is cut" do
        expect(create(:event, name: "a" * 200).slug).to eq("a" * 80)
      end
    end

    context "when the name is a page of the frontend" do
      it "gets a number" do
        expect(create(:event, name: "New").slug).to eq("new-2")
      end
    end

    context "when it's renamed" do
      it "stays the same" do
        event = create(:event, name: "Jam")

        expect { event.update!(name: "Outra") }.not_to(change { event.reload.slug })
      end
    end
  end

  describe ".by_slug_or_id" do
    let_it_be(:event) { create(:event, name: "Jam") }

    before_all { create(:event, name: "Outra") }

    context "when given a slug" do
      it "finds the event" do
        expect(described_class.by_slug_or_id("jam")).to eq([event])
      end
    end

    context "when given an id" do
      it "finds the event" do
        expect(described_class.by_slug_or_id(event.id)).to eq([event])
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
