# frozen_string_literal: true

require "rails_helper"

RSpec.describe Events::Update do
  describe ".call" do
    context "when another event takes the same itch.io jam while it's being saved" do
      it "fails with an error on itch_io_url" do
        event = create(:event)
        allow(event).to receive(:update).and_raise(ActiveRecord::RecordNotUnique)

        result = described_class.call(event:, params: { itch_io_url: "https://itch.io/jam/jam-and-friends" })

        expect(result.record.errors.details[:itch_io_url]).to eq([{ error: :taken }])
      end
    end
  end
end
