# frozen_string_literal: true

require "rails_helper"

RSpec.describe ItchIo::JamPage do
  let(:url) { "https://itch.io/jam/jam-and-friends" }
  let(:page) { file_fixture("itch_io/jam.html").read }

  describe ".canonical_url" do
    context "when it links to a page inside a jam" do
      it "returns the jam's own link" do
        expect(described_class.canonical_url(" http://www.itch.io/jam/Jam-And-Friends/entries?page=2 "))
          .to eq(url)
      end
    end

    context "when it links to another host" do
      it "returns nil" do
        expect(described_class.canonical_url("https://itch.io.example.com/jam/jam-and-friends")).to be_nil
      end
    end

    context "when it links to an itch.io page that isn't a jam" do
      it "returns nil" do
        expect(described_class.canonical_url("https://itch.io/jams")).to be_nil
      end
    end

    context "when it isn't a link" do
      it "returns nil" do
        expect(described_class.canonical_url("not a link")).to be_nil
      end
    end
  end

  describe "#call" do
    context "when the page has the jam's details" do
      before { stub_request(:get, url).to_return(body: page) }

      it "returns its name and UTC dates" do
        expect(described_class.new(url).call).to have_attributes(
          url:, name: "Jam & Friends 2027",
          starts_at: Time.utc(2026, 12, 31, 23), ends_at: Time.utc(2027, 12, 31, 22, 59, 59)
        )
      end

      it "identifies itself to itch.io" do
        described_class.new(url).call

        expect(a_request(:get, url).with(headers: { "User-Agent" => described_class::USER_AGENT })).to have_been_made
      end
    end

    context "when the page has bytes that aren't UTF-8" do
      before { stub_request(:get, url).to_return(body: page.b.sub("<body>", "<body>\xFF".b)) }

      it "still reads the jam" do
        expect(described_class.new(url).call).to be_found
      end
    end

    context "when the page has no dates" do
      before { stub_request(:get, url).to_return(body: page.sub(/new I\.ViewJam.*?\);/, "")) }

      it "isn't found" do
        expect(described_class.new(url).call).not_to be_found
      end
    end

    context "when the jam doesn't exist" do
      before { stub_request(:get, url).to_return(status: 404, body: page) }

      it "isn't found" do
        expect(described_class.new(url).call).not_to be_found
      end
    end

    context "when itch.io redirects" do
      before { stub_request(:get, url).to_return(status: 301, headers: { "Location" => "https://example.com/" }) }

      it "doesn't follow it" do
        described_class.new(url).call

        expect(a_request(:get, "https://example.com/")).not_to have_been_made
      end
    end

    context "when itch.io times out" do
      before { stub_request(:get, url).to_timeout }

      it "isn't found" do
        expect(described_class.new(url).call).not_to be_found
      end
    end

    context "when the page takes too long to arrive" do
      before do
        stub_request(:get, url).to_return(body: page)
        allow(Process).to receive(:clock_gettime).and_call_original
        allow(Process).to receive(:clock_gettime).with(Process::CLOCK_MONOTONIC)
          .and_return(0, described_class::DEADLINE + 1)
      end

      it "isn't found" do
        expect(described_class.new(url).call).not_to be_found
      end
    end

    context "when the page is too large" do
      before { stub_request(:get, url).to_return(body: page + (" " * described_class::MAX_BYTES)) }

      it "isn't found" do
        expect(described_class.new(url).call).not_to be_found
      end
    end
  end
end
