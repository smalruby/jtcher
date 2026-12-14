# 暗記カード 1 枚の記録(足すだけ)。取り消しは CardReview::Cancellation を足して表す。
class CardReview < ApplicationRecord
  RESULTS = %w[remembered forgot].freeze

  belongs_to :study_session, touch: true
  belongs_to :card
  has_one :cancellation, class_name: "CardReview::Cancellation", dependent: :destroy

  validates :result, inclusion: {in: RESULTS}
  scope :effective, -> { where.missing(:cancellation) }
end
