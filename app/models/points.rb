# ポイント(docs/adr/0012)。やったことに 1 つずつポイントを付ける。足りないことは数えない(増えるだけ)。
#   問題を 1 問解く 1 ポイント、正解すると 2 ポイント足して 3 ポイント(朝の問題・今日の復習・週テスト・模試・診断)
#   暗記カードを 1 枚めくる 1 ポイント、「覚えた」で 2 ポイント足して 3 ポイント。1 回の中で同じカードは最初の 1 回だけ(周を回してためるのは防ぐ)
#   論述: 書き終えた答案 1 問につき 10 字で 1 ポイント(1 問 40 ポイントまで)
# 取り消した押し間違いは数えない。
class Points
  QUESTION = 1
  CORRECT = 2
  CARD = 1
  REMEMBERED = 2
  ESSAY_CHARS_PER_POINT = 10
  ESSAY_MAX = 40

  def initialize(user)
    @user = user
  end

  def total = events.sum(&:last)

  # 1 回の勉強でもらったポイント(終えたときのトーストに出す)。数え方は上と同じ
  def self.for_session(study_session)
    questions = study_session.attempts.sum { QUESTION + (it.correct? ? CORRECT : 0) }
    cards = study_session.card_reviews.effective.order(:reviewed_at, :id).to_a.uniq(&:card_id)
      .sum { CARD + (it.remembered? ? REMEMBERED : 0) }
    questions + cards
  end

  def level = Level.new(total)

  # 日ごとのポイント(range の中だけ)
  def by_day(range) = events.select { range.cover?(StudyDay.today(it.first)) }.group_by { StudyDay.today(it.first) }.transform_values { it.sum(&:last) }

  private

  # [時刻, ポイント] の並び
  def events
    @events ||= attempt_events + card_events + essay_events
  end

  def attempt_events
    Attempt.joins(:study_session).where(study_sessions: {user_id: @user.id}).pluck(:answered_at, :correct)
      .map { |at, correct| [at, QUESTION + (correct ? CORRECT : 0)] }
  end

  def card_events
    CardReview.effective.joins(:study_session).where(study_sessions: {user_id: @user.id})
      .order(:reviewed_at, :id).pluck(:card_id, :study_session_id, :reviewed_at, :result)
      .uniq { |card, session, _, _| [card, session] }
      .map { |_, _, at, result| [at, CARD + ((result == "remembered") ? REMEMBERED : 0)] }
  end

  def essay_events
    @user.study_sessions.where(kind: "essay").joins(:end_record).includes(:essay_drafts, :end_record).flat_map do |s|
      s.current_drafts.map { [s.end_record.ended_at, [it.length / ESSAY_CHARS_PER_POINT, ESSAY_MAX].min] }
    end
  end
end
