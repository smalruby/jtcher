module QuestionsHelper
  # 問題文を表示する。``` で囲んだところ(擬似コード)は <pre> に、ほかは改行をそのまま見せる。
  def stem_html(text)
    parts = text.to_s.split(/^```[^\n]*\n(.*?)^```\s*$/m)
    safe_join(parts.each_with_index.map do |part, i|
      i.odd? ? tag.pre(part.chomp) : tag.div(part.strip, class: "whitespace-pre-wrap")
    end.reject { it.blank? || it == tag.div("", class: "whitespace-pre-wrap") })
  end
end
