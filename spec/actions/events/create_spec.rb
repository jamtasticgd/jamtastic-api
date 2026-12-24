# frozen_string_literal: true

require "rails_helper"

RSpec.describe Events::Create do
  describe ".call" do
    let(:params) do
      { name: "Jam", starts_at: 1.day.from_now, ends_at: 2.days.from_now,
        itch_io_url: "https://itch.io/jam/jam-and-friends" }
    end
    let(:event) { Event.new(params) }

    context "when another event takes the same itch.io jam while it's being saved" do
      before do
        create(:event, itch_io_url: params[:itch_io_url])
        allow(Event).to receive(:new).and_return(event)
        allow(event).to receive(:save).and_wrap_original do |save|
          next save.call if event.slug

          event.slug = "jam"
          raise ActiveRecord::RecordNotUnique
        end
      end

      it "fails with an error on itch_io_url" do
        expect(described_class.call(params:).record.errors).to be_of_kind(:itch_io_url, :taken)
      end
    end

    context "when another event takes the same slug while it's being saved" do
      before do
        create(:event, name: "Jam")
        allow(Event).to receive(:new).and_return(event)
        allow(event).to receive(:generate_slug).and_wrap_original do |generate_slug|
          event.slug ? generate_slug.call : event.slug = "jam"
        end
      end

      it "creates it with the next slug" do
        expect(described_class.call(params:).event.reload.slug).to eq("jam-2")
      end
    end
  end
end
