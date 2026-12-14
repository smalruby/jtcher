# 1 回の勉強のまとまり(朝の問題・風呂のカード・週テスト・模試・診断)。出す問題は始めるときに決めて残す。
# 終わりは StudySession::End を足して表す(記録は書き換えない。docs/adr/0002)。
class StudySession < ApplicationRecord
  KINDS = {"morning" => "朝の問題", "review" => "今日の復習", "bath" => "風呂の暗記カード", "weekly_test" => "週テスト", "essay" => "論述の練習", "mock" => "模試", "diagnostic" => "診断"}.freeze

  belongs_to :user
  has_many :attempts, dependent: :destroy
  has_many :card_reviews, dependent: :destroy
  has_many :exam_answers, dependent: :destroy
  has_many :essay_drafts, dependent: :destroy
  has_one :end_record, class_name: "StudySession::End", dependent: :destroy

  validates :kind, inclusion: {in: KINDS.keys}

  # Turbo Streams: 記録が増えたら、同じ人が開いているほかの画面(PC の「今日」など)を描き直させる
  broadcasts_refreshes_to ->(s) { [s.user, :study] }

  scope :recent, -> { order(started_at: :desc) }
  scope :on, ->(date) { where(started_at: date.all_day) }
  # 間隔反復と成績に数える勉強(その日のうちの復習は数えない。docs/adr/0009)
  scope :counted, -> { where.not(kind: "review") }

  def kind_label = KINDS.fetch(kind)
  def ended? = end_record.present?

  def questions
    by_key = Question.where(key: question_keys).index_by(&:key)
    question_keys.filter_map { by_key[it] }
  end

  def answered_keys = attempts.includes(:question).map { it.question.key }
  def correct_count = attempts.count(&:correct?)
  def review? = kind == "review"
  def exam? = Exam.kind?(kind)

  # --- 模試・診断 ---
  # 問題ごとの最後に選んだ答え(question_id => 記号)
  def exam_choices
    @exam_choices ||= exam_answers.order(:answered_at, :id).group_by(&:question_id).transform_values { it.last.chosen }
  end

  def deadline = started_at + time_limit_minutes.to_i.minutes

  # --- 論述の練習 ---
  def essay? = kind == "essay"

  def current_drafts
    latest = essay_drafts.order(:saved_at, :id).group_by(&:number).transform_values(&:last)
    (1..Essay::COUNT).map { latest[it] || essay_drafts.build(number: it) }
  end

  def next_question
    answered = answered_keys
    questions.find { !answered.include?(it.key) && (!review? || review_required?(it)) }
  end

  def attempt_for(question) = attempts.find { it.question_id == question.id }

  # --- 今日の復習(kind: review) ---
  # その日の朝の問題で、最後に解いた記録(問題ごと)
  def previous_attempts
    @previous_attempts ||= Attempt.joins(:study_session)
      .merge(user.study_sessions.where(kind: "morning").on(started_at.to_date))
      .order(:answered_at, :id).group_by(&:question_id).transform_values(&:last)
  end

  def previous_attempt_for(question) = previous_attempts[question.id]
  # 解き直すのは、間違えた問題と「あやしい」の印を付けた問題。正解だった問題は、はじめから正解として見せる
  def review_required?(question) = previous_attempt_for(question)&.needs_review? || false
  def required_count = review? ? questions.count { review_required?(it) } : question_keys.size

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

  def remaining_cards = cards.count { latest_card_reviews[it.id].nil? || latest_card_reviews[it.id].result == "forgot" }
  # 1 周目で、まだ一度もめくっていないカード
  def unseen_cards = cards.count { latest_card_reviews[it.id].nil? }
  # この回で、最後に「覚えた」を押したカード
  def remembered_cards = cards.count { latest_card_reviews[it.id]&.result == "remembered" }

  def latest_card_reviews
    @latest_card_reviews ||= card_reviews.effective.order(:reviewed_at, :id).group_by(&:card_id).transform_values(&:last)
  end

  def last_review = card_reviews.effective.order(:reviewed_at, :id).last
end
