# frozen_string_literal: true

require "test_helper"

class Genius::SearchTest < ActiveSupport::TestCase
  test "returns artist, songs, and next_page (page 1 includes bio)" do
    client = Minitest::Mock.new
    cache  = ActiveSupport::Cache::NullStore.new

    client.expect(
      :get,
      {
        "response" => {
          "hits" => [
            {
              "result" => {
                "primary_artist" => {
                  "id" => 42,
                  "name" => "John Mayer",
                  "image_url" => "https://img.example/john_mayer.jpg"
                }
              }
            }
          ]
        }
      },
      ["/search", { q: "john mayer" }]
    )

    client.expect(
      :get,
      {
        "response" => {
          "artist" => {
            "description" => { "plain" => "John Mayer is a US-born singer and guitar player." }
          }
        }
      },
      ["/artists/42", { text_format: "plain" }]
    )

    client.expect(
      :get,
      {
        "response" => {
          "songs" => [
            {
              "id" => 1,
              "title" => "Gravity",
              "url" => "https://genius.com/songs/1",
              "primary_artist" => { "id" => 42 },
              "release_date_components" => { "year" => 2007 },
              "header_image_thumbnail_url" => "https://images.example/1.png"
            }
          ],
          "next_page" => 2
        }
      },
      ["/artists/42/songs", { per_page: 30, page: 1, sort: "popularity" }]
    )

    service = Genius::Search.new(client: client, cache: cache)
    result = service.call(query: "john mayer", page: 1)

    assert_equal 42, result.artist.id
    assert_equal "John Mayer", result.artist.name
    assert_includes result.artist.bio.to_s, "John Mayer"

    assert_equal 1, result.songs.size
    assert_equal "Gravity", result.songs.first.title
    assert_equal 2007, result.songs.first.release_year
    assert_equal "https://images.example/1.png", result.songs.first.header_image_thumbnail_url

    assert_equal 2, result.next_page

    client.verify
  end

  test "filters out songs where the artist is not the primary artist" do
    client = Minitest::Mock.new
    cache  = ActiveSupport::Cache::NullStore.new

    client.expect(
      :get,
      {
        "response" => {
          "hits" => [
            { "result" => { "primary_artist" => { "id" => 7, "name" => "Artist X", "image_url" => nil } } }
          ]
        }
      },
      ["/search", { q: "artist x" }]
    )

    client.expect(
      :get,
      { "response" => { "artist" => { "description" => { "plain" => nil } } } },
      ["/artists/7", { text_format: "plain" }]
    )

    client.expect(
      :get,
      {
        "response" => {
          "songs" => [
            {
              "id" => 10,
              "title" => "Own Song",
              "url" => "https://genius.com/songs/10",
              "primary_artist" => { "id" => 7 }
            },
            {
              "id" => 11,
              "title" => "Feature Song",
              "url" => "https://genius.com/songs/11",
              "primary_artist" => { "id" => 999 }
            }
          ],
          "next_page" => nil
        }
      },
      ["/artists/7/songs", { per_page: 30, page: 1, sort: "popularity" }]
    )

    service = Genius::Search.new(client: client, cache: cache)
    result  = service.call(query: "artist x", page: 1)

    assert_equal ["Own Song"], result.songs.map(&:title)

    client.verify
  end
end
