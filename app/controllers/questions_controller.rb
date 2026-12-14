# 1 問を見る(答えと解説、これまでの記録)。振り返りから開く
class QuestionsController < ApplicationController
  def show
    @question = Question.find(params[:id])
    @attempts = Attempt.joins(:study_session).merge(Current.user.study_sessions).where(question: @question).order(answered_at: :desc)
  end
end
