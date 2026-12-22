# frozen_string_literal: true

# Reads a game jam's name and dates from its itch.io page, so an admin can create an event from a pasted link.
# Saves nothing. Fails when the link isn't an itch.io jam or the page can't be read.
#
# @!attribute [r] url
#   @return [String] a link to the jam on itch.io, such as `https://itch.io/jam/gmtk-jam-2026`
#
# @example
#   result = Events::FetchItchJam.call(url: "https://itch.io/jam/gmtk-jam-2026/entries")
#   result.success? #=> true
#   result.itch_jam.url #=> "https://itch.io/jam/gmtk-jam-2026"
module Events
  class FetchItchJam
    include ApplicationInteractor

    attributes :url

    def call
      canonical_url = ItchIo::JamPage.canonical_url(url)
      fail!(error: t(".not_an_itch_jam")) unless canonical_url

      itch_jam = ItchIo::JamPage.new(canonical_url).call
      fail!(error: t(".unreadable")) unless itch_jam.found?

      success(itch_jam:)
    end
  end
end
