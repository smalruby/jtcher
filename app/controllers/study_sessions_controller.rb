# 1 回の勉強のまとまりを解く画面。問題は Turbo Frame「question」の中で 1 問ずつ入れ替わる。
class StudySessionsController < ApplicationController
  def show
    @study_session = Current.user.study_sessions.find(params[:id])
    @question = @study_session.next_question
  end
end
