# 模試・診断で選んだ答え(足すだけ。同じ問題で選び直したら、新しい行を足す。最後の行が答え)
class ExamAnswer < ApplicationRecord
  belongs_to :study_session, touch: true
  belongs_to :question

  validates :chosen, inclusion: {in: Question::CHOICE_KEYS}
end
