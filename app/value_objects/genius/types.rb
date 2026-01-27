module Genius
  module Types
    Artist = Data.define(:id, :name, :image_url)
    Song = Data.define(:id, :title, :url)
    Result = Data.define(:artist, :songs, :next_page)
  end
end
