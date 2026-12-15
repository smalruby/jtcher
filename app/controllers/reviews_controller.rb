# 今日の復習を始める。今日の朝の問題で解いた問題を、解いた順に並べる(docs/adr/0009)。
class ReviewsController < ApplicationController
  def create
    keys = Attempt.joins(:study_session).merge(Current.user.study_sessions.where(kind: "morning").on(StudyDay.today))
      .includes(:question).order(:answered_at, :id).map { it.question.key }.uniq
    if keys.empty?
      redirect_to root_path, alert: "今日はまだ朝の問題を解いていません"
    else
      session = Current.user.study_sessions.create!(kind: "review", question_keys: keys, started_at: Time.current)
      redirect_to study_session_path(session)
    end
  end
end
