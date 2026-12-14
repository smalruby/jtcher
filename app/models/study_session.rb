# 1 回の勉強のまとまり(朝の問題・風呂のカード・週テスト・模試・診断)。出す問題は始めるときに決めて残す。
# 終わりは StudySession::End を足して表す(記録は書き換えない。docs/adr/0002)。
class StudySession < ApplicationRecord
  KINDS = {"morning" => "朝の問題", "bath" => "風呂の暗記カード", "weekly_test" => "週テスト", "mock" => "模試", "diagnostic" => "診断"}.freeze

  belongs_to :user
  has_many :attempts, dependent: :destroy
  has_many :card_reviews, dependent: :destroy
  has_one :end_record, class_name: "StudySession::End", dependent: :destroy

  validates :kind, inclusion: {in: KINDS.keys}

  # Turbo Streams: 記録が増えたら、同じ人が開いているほかの画面(PC の「今日」など)を描き直させる
  broadcasts_refreshes_to ->(s) { [s.user, :study] }

  scope :recent, -> { order(started_at: :desc) }

  def kind_label = KINDS.fetch(kind)
  def ended? = end_record.present?

  def questions
    by_key = Question.where(key: question_keys).index_by(&:key)
    question_keys.filter_map { by_key[it] }
  end

  def answered_keys = attempts.includes(:question).map { it.question.key }
  def next_question = questions.find { !answered_keys.include?(it.key) }
  def correct_count = attempts.count(&:correct?)

  # --- 暗記カード(kind: bath) ---
  def cards
    by_key = Card.where(key: card_keys).index_by(&:key)
    card_keys.filter_map { by_key[it] }
  end

  # 次のカード: まだ押していないカードを順に。全部押したら、この回で最後に「まだ」だったカードをもう一度
  def next_card
    latest = card_reviews.effective.order(:reviewed_at, :id).group_by(&:card_id).transform_values(&:last)
    cards.find { !latest.key?(it.id) } || cards.find { latest[it.id]&.result == "forgot" }
  end

  def remaining_cards
    latest = card_reviews.effective.order(:reviewed_at, :id).group_by(&:card_id).transform_values(&:last)
    cards.count { latest[it.id].nil? || latest[it.id].result == "forgot" }
  end

  def last_review = card_reviews.effective.order(:reviewed_at, :id).last
  def finished_all? = attempts.size >= question_keys.size
end
