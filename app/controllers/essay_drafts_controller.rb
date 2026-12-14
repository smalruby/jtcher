# 論述の答案を残す(足すだけ)。自動で残すときも、ボタンで残すときもここ。
# Turbo Streams で「保存しました」と字数を書き換える。書いている欄そのものは書き換えない(打っている字を消さないため)
class EssayDraftsController < ApplicationController
  def create
    @study_session = Current.user.study_sessions.where(kind: "essay").find(params[:study_session_id])
    return head(:unprocessable_content) if @study_session.ended?

    @drafts = (1..Essay::COUNT).filter_map do |n|
      d = params.dig(:drafts, n.to_s) or next
      @study_session.essay_drafts.create!(number: n, theme: d[:theme].to_s, body: d[:body].to_s, saved_at: Time.current)
    end
    @study_session.create_end_record!(ended_at: Time.current) if params[:finish].present?

    respond_to do |format|
      format.turbo_stream { params[:finish].present? ? redirect_to(study_session_path(@study_session)) : render }
      format.html { redirect_to study_session_path(@study_session) }
    end
  end
end
