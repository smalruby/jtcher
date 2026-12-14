# 暗記カード 1 枚の記録(足すだけ)。取り消しは CardReview::Cancellation を足して表す。
class CardReview < ApplicationRecord
  RESULTS = %w[remembered forgot].freeze

  belongs_to :study_session, touch: true
  belongs_to :card
  has_one :cancellation, class_name: "CardReview::Cancellation", dependent: :destroy

  validates :result, inclusion: {in: RESULTS}
  scope :effective, -> { where.missing(:cancellation) }

  def self.record!(study_session:, card:, result:, now: Time.current)
    study_session.card_reviews.create!(card:, result:, reviewed_at: now)
  end

  # 押し間違いの取り消し(取り消しの出来事を足す)
  def cancel!(now: Time.current)
    create_cancellation!(cancelled_at: now)
    study_session.touch
  end

  def remembered? = result == "remembered"
end
