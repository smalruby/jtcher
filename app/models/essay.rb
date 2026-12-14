# 論述の練習(第 2 次の論述に向けて)。300〜400 字を 2 問、60 分。
# 答案は本人が書く。アプリは時間を計り、字数を数え、残すだけ。講評は「講評を頼む文」をコピーして Claude に頼む。
module Essay
  COUNT = 2
  MINUTES = 60
  MIN_CHARS = 300
  MAX_CHARS = 400

  # Claude に貼る文。答案を書き直させない(講評だけ)
  def self.review_request(drafts)
    [
      "高等学校(情報)教員資格認定試験の論述の練習です。300〜400 字の答案を #{drafts.size} 問書きました。",
      "講評してください。良いところ、足りないところ、論の組み立て、用語の正しさを挙げてください。",
      "書き直した答案や模範解答は書かないでください(自分で書き直します)。",
      "",
      *drafts.flat_map { |d| ["## 問#{d.number}: #{d.theme.presence || "(テーマ未記入)"}(#{d.length} 字)", d.body, ""] }
    ].join("\n")
  end
end
