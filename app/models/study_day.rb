# 勉強の 1 日。区切りは 0 時ではなく朝 4 時(docs/adr/0015)。
# 夜中 0 時を過ぎてからの風呂の暗記カードや見返しも、その夜の分として数える。
module StudyDay
  START_HOUR = 4

  module_function

  # その時刻が入る勉強の日
  def today(now = Time.current) = (now - START_HOUR.hours).to_date
  # その日の始まり(朝 4 時)から、次の日の朝 4 時の前まで
  def range(date = today) = start(date)...start(date + 1)
  def start(date) = date.in_time_zone.change(hour: START_HOUR)
end
