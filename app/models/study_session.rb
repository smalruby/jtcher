# 1 回の勉強のまとまり(朝の問題・風呂のカード・週テスト・模試・診断)。出す問題は始めるときに決めて残す。
# 終わりは StudySession::End を足して表す(記録は書き換えない。docs/adr/0002)。
class StudySession < ApplicationRecord
  KINDS = {"morning" => "朝の問題", "review" => "今日の復習", "bath" => "今日の暗記カード", "bath_review" => "暗記カードの見返し", "weekly_test" => "週テスト", "check" => "理解度チェック", "essay" => "論述の練習", "mock" => "模試", "diagnostic" => "診断"}.freeze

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
  scope :on, ->(date) { where(started_at: StudyDay.range(date)) }
  # 間隔反復と成績に数える勉強(その日のうちの復習は数えない。docs/adr/0009)
  scope :counted, -> { where.not(kind: "review") }
  # 暗記カードの出番(Cards::Schedule)に数える勉強。見返しは数えない
  scope :card_counted, -> { where(kind: "bath") }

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
  def exam_choices = latest_exam_answers.transform_values(&:chosen)
  def exam_confidences = latest_exam_answers.transform_values(&:confidence)

  def latest_exam_answers
    @latest_exam_answers ||= exam_answers.order(:answered_at, :id).group_by(&:question_id).transform_values(&:last)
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

  # 途中でやめた朝の問題(終えておらず、まだ解いていない問題がある)。その日のいちばん新しいもの
  def self.unfinished_morning(date = StudyDay.today)
    where(kind: "morning").on(date).where.missing(:end_record).recent.detect(&:next_question)
  end

  # 最初に出す問題。今日の復習は、暗記カードのように 1 問目から順に見直す(正解した問題も解説を見られる)
  def first_question
    (review? && attempts.empty?) ? questions.first : next_question
  end

  # 順番で次の問題(今日の復習の「次へ」)。最後の問題なら nil
  def question_after(question)
    i = question_keys.index(question.key)
    i && questions.find { it.key == question_keys[i + 1] }
  end

  # --- 今日の復習(kind: review) ---
  # その日の朝の問題で、最後に解いた記録(問題ごと)
  def previous_attempts
    @previous_attempts ||= Attempt.joins(:study_session)
      .merge(user.study_sessions.where(kind: "morning").on(StudyDay.today(started_at)))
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

  def cards? = kind.in?(%w[bath bath_review])

  # 周: 1 周目は全部のカードを順に。2 周目からは「まだ」のカードだけ(「覚えた」はとばす)。
  # 次のカード: いまの周で、まだ見ていないカードを順に。周のカードを見終えたら、次の周へ
  # 風呂の暗記カードは BATH_ROUNDS 周まで。その日に何度くり返すより、日をまたいで思い出すほうが残るので、
  # 残った「まだ」は明日に回す(docs/adr/0015)。見返しは本人が選んで回すので、周の上限はない
  BATH_ROUNDS = 3

  def next_card = current_round_cards.first

  def round
    return 1 if unseen_cards.positive?
    return nil if forgot_cards.empty?
    r = forgot_cards.map { review_counts[it.id] }.min + 1
    r unless kind == "bath" && r > BATH_ROUNDS
  end

  # 周の上限まで回して、「まだ」が残ったまま終わった(明日に回す)
  def rounds_used_up? = round.nil? && forgot_cards.any?

  # いまの周で残っているカード(順番どおり)
  def current_round_cards
    return cards.reject { latest_card_reviews.key?(it.id) } if unseen_cards.positive?
    return [] unless round
    min = forgot_cards.map { review_counts[it.id] }.min
    forgot_cards.select { review_counts[it.id] == min }
  end

  def forgot_cards = cards.select { latest_card_reviews[it.id]&.result == "forgot" }
  def remaining_cards = forgot_cards.size + unseen_cards
  # 1 周目で、まだ一度もめくっていないカード
  def unseen_cards = cards.count { latest_card_reviews[it.id].nil? }
  # この回で、最後に「覚えた」を押したカード
  def remembered_cards = cards.count { latest_card_reviews[it.id]&.result == "remembered" }

  def latest_card_reviews
    @latest_card_reviews ||= card_reviews.effective.order(:reviewed_at, :id).group_by(&:card_id).transform_values(&:last)
  end

  def review_counts
    @review_counts ||= card_reviews.effective.group(:card_id).count.tap { it.default = 0 }
  end

  def last_review = card_reviews.effective.order(:reviewed_at, :id).last
end
