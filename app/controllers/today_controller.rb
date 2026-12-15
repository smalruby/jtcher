# 今日の画面。中の数字は Turbo Frame(today_summary)で遅れて読み込み、
# ほかの端末で解いたときは Turbo Streams の refresh で描き直す(StudySession の broadcasts_refreshes_to)。
class TodayController < ApplicationController
  def show
    @picker = Morning::Picker.new(Current.user)
    @schedule = Cards::Schedule.new(Current.user)
    # 今日の朝の問題の結果(解いたあとは、復習を主にする)
    @unfinished_morning = Current.user.study_sessions.unfinished_morning
    @morning_attempts = Attempt.joins(:study_session).merge(Current.user.study_sessions.where(kind: "morning").on(Date.current)).to_a
    latest = @morning_attempts.group_by(&:question_id).values.map { it.max_by(&:answered_at) }
    @morning_count = latest.size
    @morning_correct = latest.count(&:correct?)
    @to_review = latest.count(&:needs_review?)
    @cards_today = Cards::Today.new(Current.user)
    @points = Points.new(Current.user)
    @week = WeekPlan.new(Current.user, points: @points)
    @recent = Current.user.study_sessions.recent.includes(:attempts, :end_record).limit(8)
  end
end
