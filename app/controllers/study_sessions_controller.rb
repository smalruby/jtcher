# 1 回の勉強のまとまりを解く画面。問題は Turbo Frame「question」、暗記カードは「card」の中で 1 つずつ入れ替わる。
class StudySessionsController < ApplicationController
  def show
    @study_session = Current.user.study_sessions.find(params[:id])
    if @study_session.kind == "bath"
      @card = @study_session.next_card
      render :bath
    elsif @study_session.essay?
      @drafts = @study_session.current_drafts
      render(@study_session.ended? ? :essay_result : :essay)
    elsif @study_session.exam?
      @question = @study_session.questions.find { !@study_session.exam_choices.key?(it.id) } || @study_session.questions.first
      render(@study_session.ended? ? :exam_result : :exam)
    else
      @question = @study_session.next_question
    end
  end
end
