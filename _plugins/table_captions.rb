# frozen_string_literal: true

require "cgi"

# Insert a screen-reader caption on Markdown tables listed in front matter.
# Pages set table_captions to an array of strings, one per table in document
# order. Each caption is added as <caption class="sr-only">...</caption>
# immediately after the matching <table> opening tag. A table that already
# has a caption is left unchanged. Caption text is HTML-escaped.
#
# cookie-policy.html is hand-written HTML and carries its caption in the
# page source, so this hook does not need a table_captions list there.
#
# Runs on converted post and page content, before layouts wrap tables.
module TableCaptions
  TABLE_RE = /<table\b[\s\S]*?<\/table>/i
  TABLE_OPEN_RE = /<table\b[^>]*>/i
  CAPTION_RE = /<caption\b/i

  module_function

  def apply(html, captions)
    return html unless html&.include?("<table")

    list = Array(captions).map { |caption| caption.to_s }
    return html if list.empty?

    index = 0
    html.gsub(TABLE_RE) do |table|
      caption = list[index]
      index += 1
      insert_caption(table, caption)
    end
  end

  def insert_caption(table, caption)
    return table if caption.nil? || caption.empty?
    return table if table.match?(CAPTION_RE)

    escaped = CGI.escapeHTML(caption)
    table.sub(TABLE_OPEN_RE) { |open_tag| %(#{open_tag}<caption class="sr-only">#{escaped}</caption>) }
  end
end

[:pages, :posts, :documents].each do |owner|
  Jekyll::Hooks.register owner, :post_render do |doc|
    captions = doc.data["table_captions"]
    next if captions.nil?

    doc.output = TableCaptions.apply(doc.output, captions)
  end
end
