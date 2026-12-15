# 今週のポイント(docs/adr/0012)。足りないことではなく「あと何ポイント獲得できるか」を出す。
# 獲得できるポイント: 今日まだしていないこと(朝の問題・出番のカード)と、残りの日の見込み(朝 9 問・カード平均 14 枚、日曜の週テスト 30 問)。
# どれも全部正解・全部覚えたときのポイント。
class WeekPlan
  MORNING = Morning::Picker::DEFAULT_COUNT * (Points::QUESTION + Points::CORRECT)
  CARDS_PER_DAY = 14
  CARD_DAY = CARDS_PER_DAY * (Points::CARD + Points::REMEMBERED)
  WEEKLY_TEST = 30 * (Points::QUESTION + Points::CORRECT)

  Day = Data.define(:date, :points) do
    def future? = date > StudyDay.today
    def today? = date == StudyDay.today
  end

  def initialize(user, today: StudyDay.today, points: Points.new(user))
    @user = user
    @today = today
    @points = points
  end

  def days
    @days ||= begin
      earned = @points.by_day(@today.all_week)
      @today.all_week.map { Day.new(date: it, points: earned.fetch(it, 0)) }
    end
  end

  def earned = days.sum(&:points)

  def available
    sessions = @user.study_sessions.on(@today)
    today = 0
    today += MORNING unless sessions.where(kind: "morning").joins(:attempts).exists?
    today += Cards::Schedule.new(@user).deck.size * (Points::CARD + Points::REMEMBERED)
    future = days.count(&:future?) * (MORNING + CARD_DAY)
    weekly = @user.study_sessions.where(kind: "weekly_test", started_at: StudyDay.start(@today.all_week.first)..).exists? ? 0 : WEEKLY_TEST
    today + future + weekly
  end
end
