# 勉強のまとまりを終えた、という出来事
class StudySession::End < ApplicationRecord
  self.table_name = "study_session_ends"
  belongs_to :study_session, touch: true
  validates :ended_at, presence: true
end
