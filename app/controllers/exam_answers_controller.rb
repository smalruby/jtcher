# 模試・診断で選ぶ。Turbo Streams で、問題の枠(question)・番号(exam_nav)・答えた数(exam_count)を書き換える。
class ExamAnswersController < ApplicationController
  def create
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    return redirect_to(study_session_path(@study_session)) if @study_session.ended?

    @question = @study_session.questions.find { it.id == params[:question_id].to_i } or raise ActiveRecord::RecordNotFound
    confidence = params[:confidence].presence_in(Attempt::CONFIDENCES.keys)
    # 理解度チェックは、自信を選んでから答える
    return redirect_to(study_session_question_path(@study_session, @question.key)) if Exam.confidence?(@study_session.kind) && !confidence
    @study_session.exam_answers.create!(question: @question, chosen: params[:chosen], confidence:, answered_at: Time.current)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to study_session_path(@study_session) }
    end
  end
end
