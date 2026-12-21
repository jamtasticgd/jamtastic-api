# frozen_string_literal: true

require "rails_helper"

RSpec.describe Events::Destroy do
  describe ".call" do
    context "when a team is created while the event is being deleted" do
      it "fails with a message" do
        event = create(:event)
        allow(event).to receive(:destroy).and_raise(ActiveRecord::InvalidForeignKey)

        expect(described_class.call(event:).error).to eq("Esta jam tem times e não pode ser excluída.")
      end
    end
  end
end
