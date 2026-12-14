# 今日の画面。中の数字は Turbo Frame(today_summary)で遅れて読み込み、
# ほかの端末で解いたときは Turbo Streams の refresh で描き直す(StudySession の broadcasts_refreshes_to)。
class TodayController < ApplicationController
  def show
    @picker = Morning::Picker.new(Current.user)
    @schedule = Cards::Schedule.new(Current.user)
    @recent = Current.user.study_sessions.recent.includes(:attempts, :end_record).limit(8)
  end
end
