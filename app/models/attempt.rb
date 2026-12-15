# 1 問を解いた記録(足すだけ)。unsure は「あやしい(勘で当たったかも)」の印。
class Attempt < ApplicationRecord
  belongs_to :study_session, touch: true
  belongs_to :question

  # 答えるときの自信。ある以外は自信なし(unsure: あやしい)とみなす(docs/adr/0014)
  CONFIDENCES = {"sure" => "ある", "unsure" => "ない", "unknown" => "わからない"}.freeze

  validates :chosen, inclusion: {in: Question::CHOICE_KEYS}
  validates :confidence, inclusion: {in: CONFIDENCES.keys}, allow_nil: true
  validates :question_id, uniqueness: {scope: :study_session_id, message: "はこのまとまりで解きました"}

  scope :chronological, -> { order(:answered_at, :id) }

  # 解いた記録を作る入口。正誤と教材の版は問題から決める。
  def self.answer!(study_session:, question:, chosen:, unsure: false, confidence: nil, seconds: nil, now: Time.current)
    confidence = confidence.presence
    unsure = confidence ? confidence != "sure" : (ActiveModel::Type::Boolean.new.cast(unsure) || false)
    study_session.attempts.create!(question:, chosen:, correct: question.correct?(chosen), unsure:, confidence:,
      seconds:, content_version: question.content_version, answered_at: now)
  end

  # 自信があった(自信を選ぶ前の記録は「あやしい」の印がないこと)
  def confident? = confidence ? confidence == "sure" : !unsure?

  # 復習が要る: 間違えた、または「あやしい」
  def needs_review? = !correct? || unsure?
end
