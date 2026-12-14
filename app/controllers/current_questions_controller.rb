# Turbo Frame「question」の中身: まだ解いていない次の問題(全部解いたら終わりの画面)
class CurrentQuestionsController < ApplicationController
  def show
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    @question = @study_session.next_question
  end
end
