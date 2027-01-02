# frozen_string_literal: true

# Give table header cells a scope when the layout replace cannot see them.
# Markdown posts already get scope="col" on bare kramdown <th> tags in
# post.html. This hook covers the remaining cases on every rendered page:
# header cells that already have attributes, and <th> cells used as the
# first cell of a body row. An existing scope is left unchanged, except
# a body-row header that the layout replace marked as col is corrected
# to row.
#
# Runs after layouts so cookie-policy.html and posts share one pass.
# Captions are not added.
module TableHeaderScope
  TABLE_RE = /<table\b[\s\S]*?<\/table>/i
  THEAD_RE = /<thead\b[\s\S]*?<\/thead>/i
  TBODY_RE = /<tbody\b[\s\S]*?<\/tbody>/i
  ROW_RE = /<tr\b[\s\S]*?<\/tr>/i
  TH_OPEN_RE = /<th\b([^>]*)>/i
  FIRST_BODY_TH_RE = /(<tr\b[^>]*>\s*)<th\b([^>]*)>/i
  SCOPE_RE = /\bscope\s*=/i
  COL_SCOPE_RE = /\bscope\s*=\s*(['"]?)col\1/i

  module_function

  def apply(html)
    return html unless html&.include?("<th")

    html.gsub(TABLE_RE) { |table| scope_table(table) }
  end

  def scope_table(table)
    table = table.sub(THEAD_RE) { |thead| scope_thead(thead) }
    return table.gsub(TBODY_RE) { |tbody| scope_tbody(tbody) } if table.match?(TBODY_RE)

    thead = table[THEAD_RE].to_s
    body = thead.empty? ? table : table.sub(THEAD_RE, "")
    "#{thead}#{scope_tbody(body)}"
  end

  def scope_thead(thead)
    thead.gsub(TH_OPEN_RE) { |tag| add_scope(tag, "col") }
  end

  def scope_tbody(tbody)
    tbody.gsub(ROW_RE) { |row| scope_body_row(row) }
  end

  def scope_body_row(row)
    row.sub(FIRST_BODY_TH_RE) do
      prefix = Regexp.last_match(1)
      attrs = Regexp.last_match(2)
      "#{prefix}#{ensure_row_scope("<th#{attrs}>")}"
    end
  end

  def add_scope(tag, value)
    return tag if tag.match?(SCOPE_RE)

    tag.sub(/\A<th\b/i, %(<th scope="#{value}"))
  end

  def ensure_row_scope(tag)
    return add_scope(tag, "row") unless tag.match?(SCOPE_RE)
    return tag unless tag.match?(COL_SCOPE_RE)

    tag.sub(COL_SCOPE_RE, 'scope="row"')
  end
end

[:pages, :posts, :documents].each do |owner|
  Jekyll::Hooks.register owner, :post_render do |doc|
    doc.output = TableHeaderScope.apply(doc.output)
  end
end
