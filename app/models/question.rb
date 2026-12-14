# 4 択の問題(問題集・過去問・模試)。教材パックから取り込む。
class Question < ApplicationRecord
  CHOICE_KEYS = %w[ア イ ウ エ].freeze

  has_many :attempts, dependent: :restrict_with_exception
  belongs_to :chapter, primary_key: :number, foreign_key: :chapter_number, optional: true, inverse_of: false

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:source, :position) }

  def correct?(choice) = choice.to_s == answer
  def label = "#{"第#{chapter_number}章 " if chapter_number}問#{position}"
end
