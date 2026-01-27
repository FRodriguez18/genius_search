# app/services/genius/search_artist_and_songs.rb
module Genius
  class Search
    PER_PAGE = 20

    def initialize(client: Client.new, cache: Rails.cache)
      @client = client
      @cache  = cache
    end

    def call(query:, page: 1)
      artist = find_artist(query)
      songs_result = fetch_songs(artist_id: artist.id, page: page)

      Genius::Types::Result.new(
        artist: artist,
        songs: songs_result.fetch(:songs),
        next_page: songs_result.fetch(:next_page)
      )
    end

    private

    def find_artist(query)
      key = "genius:artist:by_query:#{query.downcase}"

      @cache.fetch(key, expires_in: 10.minutes, race_condition_ttl: 5) do
        body = @client.get("/search", q: query)
        hits = body.dig("response", "hits") || []

        raise Errors::NotFound if hits.empty?

        artist_json = hits.first.dig("result", "primary_artist")
        raise Errors::NotFound if artist_json.blank?

        Genius::Types::Artist.new(
          id: artist_json["id"],
          name: artist_json["name"],
          image_url: artist_json["image_url"]
        )
      end
    end

    def fetch_songs(artist_id:, page:)
      key = "genius:artist:#{artist_id}:songs:page:#{page}"

      @cache.fetch(key, expires_in: 10.minutes, race_condition_ttl: 5) do
        body = @client.get("/artists/#{artist_id}/songs", per_page: PER_PAGE, page: page)
        songs_json = body.dig("response", "songs") || []

        # Filter to only keep songs where the artist is the primary artist
        songs_json.select! do |s|
          s.dig("primary_artist", "id").to_i == artist_id.to_i
        end

        songs = songs_json.map do |s|
          Genius::Types::Song.new(id: s["id"], title: s["title"], url: s["url"])
        end

        next_page = body.dig("response", "next_page")
        { songs: songs, next_page: next_page }
      end
    end

  end
end
