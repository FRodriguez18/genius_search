# frozen_string_literal: true

require "test_helper"

class SearchesControllerTest < ActionDispatch::IntegrationTest
  test "results turbo_stream page 2 appends songs and updates sentinel" do
    fake_service = Object.new
    fake_service.define_singleton_method(:call) do |query:, page:, **|
      Genius::Types::Result.new(
        artist: Genius::Types::Artist.new(id: 1, name: "Elton John", image_url: nil, bio: nil),
        songs: [
          Genius::Types::Song.new(
            id: 2,
            title: "Rocket Man",
            url: "https://genius.com/songs/2",
            header_image_thumbnail_url: nil,
            release_year: 1972
          )
        ],
        next_page: 3
      )
    end

    # IMPORTANT: .new is called with no args, so the stub must accept anything
    new_stub = ->(*args, **kwargs) { fake_service }

    Genius::Search.stub(:new, new_stub) do
      get results_search_path(q: "elton john", page: 2, format: :turbo_stream)

      assert_response :success
      assert_equal "text/vnd.turbo-stream.html", response.media_type
      assert_includes response.body, %(<turbo-stream action="append" target="songs")
      assert_includes response.body, "Rocket Man"
      assert_includes response.body, %(<turbo-stream action="replace" target="infinite-scroll-sentinel")
    end
  end
end
