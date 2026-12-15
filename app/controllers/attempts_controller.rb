# 答える。Turbo Streams で、問題の枠(question)・進み具合(session_progress)・○×の並び(session_tally)の 3 か所を書き換える。
class AttemptsController < ApplicationController
  include LevelUp

  def create
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    question = @study_session.questions.find { it.id == params[:question_id].to_i } or raise ActiveRecord::RecordNotFound
    # 朝の問題と今日の復習は、自信(ある / ない / わからない)を選んでから答える
    return redirect_to(study_session_path(@study_session)) unless Attempt::CONFIDENCES.key?(params[:confidence])
    @attempt = with_level_up { Attempt.answer!(study_session: @study_session, question:, chosen: params[:chosen], confidence: params[:confidence], seconds: seconds) }

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to study_session_path(@study_session) }
    end
  rescue ActiveRecord::RecordInvalid
    # 二重に送った(連打・戻る)ときは、いまの状態の画面に戻す
    redirect_to study_session_path(@study_session)
  end

  private

  def seconds
    shown = params[:shown_at].to_i
    shown.positive? ? (Time.current.to_i - shown).clamp(0, 3600) : nil
  end
end
