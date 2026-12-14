# 論述の練習を始める
class EssaysController < ApplicationController
  def new
    @past = Current.user.study_sessions.where(kind: "essay").includes(:essay_drafts, :end_record).recent.limit(8)
  end

  def create
    session = Current.user.study_sessions.create!(kind: "essay", question_keys: [], time_limit_minutes: Essay::MINUTES, started_at: Time.current)
    redirect_to study_session_path(session)
  end
end
