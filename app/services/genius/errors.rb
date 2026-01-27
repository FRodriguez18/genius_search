module Genius
  module Errors
    class Base < StandardError; end
    class NotFound < Base; end
    class UpstreamTimeout < Base; end
    class UpstreamError < Base; end
  end
end