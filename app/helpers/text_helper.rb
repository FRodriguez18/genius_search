# frozen_string_literal: true

module TextHelper
  def truncate_at_sentence(text, max_length:)
    return if text.blank?
    return text if text.length <= max_length

    snippet = text[0...max_length]

    # Find the last sentence-ending punctuation before the limit
    cutoff =
      snippet.rindex(".") ||
      snippet.rindex("!") ||
      snippet.rindex("?")

    return snippet.strip if cutoff.nil?

    snippet[0..cutoff].strip
  end
end
