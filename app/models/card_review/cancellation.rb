# 暗記カードの記録を取り消した(押し間違い)、という出来事
class CardReview::Cancellation < ApplicationRecord
  self.table_name = "card_review_cancellations"
  belongs_to :card_review
  validates :cancelled_at, presence: true
end
