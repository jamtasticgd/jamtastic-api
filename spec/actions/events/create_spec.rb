# frozen_string_literal: true

require "rails_helper"

RSpec.describe Events::Create do
  describe ".call" do
    context "when another event takes the same itch.io jam while it's being saved" do
      before { allow_any_instance_of(Event).to receive(:save).and_raise(ActiveRecord::RecordNotUnique) }

      it "fails with an error on itch_io_url" do
        params = { name: "Jam", starts_at: 1.day.from_now, ends_at: 2.days.from_now,
                   itch_io_url: "https://itch.io/jam/jam-and-friends" }

        expect(described_class.call(params:).record.errors.details[:itch_io_url]).to eq([{ error: :taken }])
      end
    end
  end
end
