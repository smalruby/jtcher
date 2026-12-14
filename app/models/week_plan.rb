# 今週の計画との差。計画は「毎日、朝の問題と風呂の暗記カード」(app-design の使う場面)。
# 月曜から今日までの各日に、朝の問題を解いたか・暗記カードを押したかを見る。
class WeekPlan
  Day = Data.define(:date, :morning, :bath) do
    def future? = date > Date.current
  end

  def initialize(user, today: Date.current)
    @user = user
    @today = today
  end

  def days
    @days ||= begin
      range = @today.all_week
      sessions = @user.study_sessions.where(started_at: range.first.beginning_of_day..range.last.end_of_day)
      morning = Attempt.where(study_session: sessions.where(kind: "morning")).pluck(:answered_at).map(&:to_date).to_set
      bath = CardReview.effective.where(study_session: sessions.where(kind: "bath")).pluck(:reviewed_at).map(&:to_date).to_set
      range.map { Day.new(date: it, morning: morning.include?(it), bath: bath.include?(it)) }
    end
  end

  def past_days = days.reject(&:future?)
  def missed = past_days.sum { (it.morning ? 0 : 1) + (it.bath ? 0 : 1) }
end
