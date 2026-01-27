module Genius
  module Types
    Artist = Data.define(:id, :name, :image_url, :bio)
    Song = Data.define(:id, :title, :url, :header_image_thumbnail_url, :release_year)
    Result = Data.define(:artist, :songs, :next_page)
  end
end
