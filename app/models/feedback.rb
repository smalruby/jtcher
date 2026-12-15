# AI への要望。jtcher を使っていて「直してほしい」と思ったことを書き残す(docs/adr/0013)。
# 書き足すだけで、反映したかどうかは持たない。AI はスキル /jtcher-feedback で新しいものから読む。
class Feedback < ApplicationRecord
  # 種類ごとの欄: [名前, 見出し, 書き方の例]
  CATEGORIES = {
    "trouble" => {label: "困った", fields: [
      ["doing", "何をしていたか", "例: 今日の問題を解いている途中で、下のカードタブを押し間違えた"],
      ["happened", "何が起きたか", "例: 今日の問題が終わったことになり、見直しで 7 問しか出なかった"],
      ["expected", "本当はどうなってほしいか", "例: 途中なら再開を選べる。全部正解でも見直せる"]
    ]},
    "request" => {label: "こうしてほしい", fields: [
      ["where", "どの画面で", "例: 今日の画面の「今週」"],
      ["want", "こうしてほしい", "例: 先週との比べが見たい"],
      ["reason", "理由", "例: 伸びているかが分かると続けやすい"]
    ]},
    "content" => {label: "内容のまちがい", fields: [
      ["where", "どこが", "例: 解説の 2 行目の年号"],
      ["correct", "正しくは", "例: 2022 年"],
      ["basis", "根拠(あれば)", "例: 学習指導要領の第 1 章"]
    ]}
  }.freeze
  REPRODUCIBILITY = {"always" => "毎回起きる", "once" => "1 回だけ", "unknown" => "分からない"}.freeze

  belongs_to :user
  belongs_to :question, optional: true
  has_one_attached :screenshot

  validates :category, inclusion: {in: CATEGORIES.keys}
  validates :reproducibility, inclusion: {in: REPRODUCIBILITY.keys}, allow_nil: true
  validate :something_written

  scope :recent, -> { order(created_at: :desc, id: :desc) }

  def self.fields(category) = CATEGORIES.fetch(category)[:fields]
  def category_label = CATEGORIES.fetch(category)[:label]
  def fields = self.class.fields(category)
  def picked_timeline = timeline.select { it["picked"] }
  # 一覧に出す 1 行(最初に書いた欄)
  def summary = fields.filter_map { answers[it[0]].presence }.first.to_s

  private

  def something_written
    errors.add(:base, "どれか 1 つの欄に書いてください") if fields_blank?
  end

  def fields_blank? = CATEGORIES.key?(category) && fields.all? { answers[it[0]].blank? }
end
