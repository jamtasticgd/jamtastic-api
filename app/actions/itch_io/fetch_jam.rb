# frozen_string_literal: true

# Reads a game jam's name and dates from its itch.io page, so an admin can create an event from a pasted link.
# Saves nothing. Fails when the link isn't an itch.io jam or the page can't be read.
#
# @!attribute [r] url
#   @return [String] a link to the jam on itch.io, such as `https://itch.io/jam/gmtk-jam-2026`
#
# @example
#   result = ItchIO::FetchJam.call(url: "https://itch.io/jam/gmtk-jam-2026/entries")
#   result.success? #=> true
#   result.jam.url #=> "https://itch.io/jam/gmtk-jam-2026"
module ItchIO
  class FetchJam
    include ApplicationInteractor

    attributes :url

    def call
      canonical_url = ItchIO::JamPage.canonical_url(url)
      fail!(error: t(".not_a_jam")) unless canonical_url

      jam = ItchIO::JamPage.new(canonical_url).call
      fail!(error: t(".unreadable")) unless jam.found?

      success(jam:)
    end
  end
end
