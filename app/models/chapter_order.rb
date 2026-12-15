# 出題を章ごとにまとめる(第 1 章, 第 1 章, 第 10 章, 第 10 章 …)。章の並びは、はじめに出てきた順のまま。
# 章をまたいで交互に出すと、頭を切り替えるのが大変なため(docs/adr/0014)
module ChapterOrder
  def self.group(items) = items.group_by(&:chapter_number).values.flatten
end
