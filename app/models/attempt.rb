# 1 問を解いた記録(足すだけ)。unsure は「あやしい(勘で当たったかも)」の印。
class Attempt < ApplicationRecord
  belongs_to :study_session, touch: true
  belongs_to :question

  validates :chosen, inclusion: {in: Question::CHOICE_KEYS}
  validates :question_id, uniqueness: {scope: :study_session_id, message: "はこのまとまりで解きました"}

  scope :chronological, -> { order(:answered_at, :id) }

  # 解いた記録を作る入口。正誤と教材の版は問題から決める。
  def self.answer!(study_session:, question:, chosen:, unsure: false, seconds: nil, now: Time.current)
    study_session.attempts.create!(question:, chosen:, correct: question.correct?(chosen), unsure: ActiveModel::Type::Boolean.new.cast(unsure) || false,
      seconds:, content_version: question.content_version, answered_at: now)
  end

  # 復習が要る: 間違えた、または「あやしい」
  def needs_review? = !correct? || unsure?
end
