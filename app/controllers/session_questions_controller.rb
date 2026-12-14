# 番号を押して開いた問題(Turbo Frame「question」の中身)。解いた問題は答えたところを、まだなら問題を出す。
class SessionQuestionsController < ApplicationController
  def show
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    @question = @study_session.questions.find { it.key == params[:key] } or raise ActiveRecord::RecordNotFound
    if @study_session.exam?
      render partial: "exams/question_frame", locals: {study_session: @study_session, question: @question}
    else
      render "current_questions/show"
    end
  end
end
