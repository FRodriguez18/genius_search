# app/services/genius/search_artist_and_songs.rb
module Genius
  class Search
    PER_PAGE = 30

    def initialize(client: Client.new, cache: Rails.cache)
      @client = client
      @cache = cache
    end

    def call(query:, page: 1)
      artist_json = find_artist(query)

      bio = nil
      bio = fetch_artist_bio(artist_json["id"]) if page.to_i == 1

      artist = Genius::Types::Artist.new(
        id: artist_json["id"],
        name: artist_json["name"],
        image_url: artist_json["image_url"],
        bio: bio
      )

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
        body = @client.get("/search", { q: query })
        hits = body.dig("response", "hits") || []

        raise Errors::NotFound if hits.empty?

        find_matching_artist(hits, query)
      end
    end

    def find_matching_artist(hits, query)
      artists = hits.map { |h| h["result"]["primary_artist"] }

      # First, we search the results for any artist that matches the query.
      artist = artists.find do |a|
        a["name"].match?(/#{query}/i)
      end

      # If there's no match, we use tally to get the most frequent primary artist in the search results.
      unless artist.present?
        artist, = artists.tally.max_by(&:last)
      end

      raise Errors::NotFound if artist.blank?

      artist
    end

    def fetch_artist_bio(artist_id)
      key = "genius:artist:#{artist_id}:bio"

      @cache.fetch(key, expires_in: 1.day, race_condition_ttl: 10) do
        body = @client.get("/artists/#{artist_id}", { text_format: "plain" })
        body.dig("response", "artist", "description", "plain").presence ||
          body.dig("response", "artist", "description").to_s.presence
      end
    rescue Genius::Errors::UpstreamTimeout, Genius::Errors::UpstreamError
      nil
    end

    def fetch_songs(artist_id:, page:)
      key = "genius:artist:#{artist_id}:songs:page:#{page}"

      @cache.fetch(key, expires_in: 10.minutes, race_condition_ttl: 5) do
        body = @client.get("/artists/#{artist_id}/songs", { per_page: PER_PAGE, page: page, sort: "popularity" })
        songs_json = body.dig("response", "songs") || []

        # Filter to only keep songs where the artist is the primary artist
        songs_json.select! do |s|
          s.dig("primary_artist", "id").to_i == artist_id.to_i
        end

        songs = songs_json.map do |s|
          Genius::Types::Song.new(
            id: s["id"],
            title: s["title"],
            url: s["url"],
            release_year: s.dig("release_date_components", "year"),
            header_image_thumbnail_url: s["header_image_thumbnail_url"]
          )
        end

        next_page = body.dig("response", "next_page")
        { songs: songs, next_page: next_page }
      end
    end
  end
end
