# 勉強のまとまりを終える(終わりの出来事を足す)
class StudySessionEndsController < ApplicationController
  def create
    study_session = Current.user.study_sessions.find(params[:study_session_id])
    study_session.create_end_record!(ended_at: Time.current) unless study_session.ended?
    redirect_to root_path, notice: "おつかれさまでした。#{study_session.attempts.size} 問中 #{study_session.correct_count} 問正解です"
  end
end
