module NotesHelper
  # ノートの Markdown を HTML にする。教材パックの中の HTML は使わない(filter_html)
  def note_html(markdown)
    renderer = Redcarpet::Render::HTML.new(filter_html: true, safe_links_only: true, hard_wrap: true)
    Redcarpet::Markdown.new(renderer, tables: true, fenced_code_blocks: true, autolink: true, strikethrough: true).render(markdown.to_s).html_safe # rubocop:disable Rails/OutputSafety
  end
end
