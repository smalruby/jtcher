# 論述の答案(足すだけ。最後の行がいまの答案)。本人が書いたものだけを残す
class EssayDraft < ApplicationRecord
  belongs_to :study_session, touch: true

  validates :number, inclusion: {in: 1..Essay::COUNT}

  def length = body.gsub(/\s/, "").size
end
