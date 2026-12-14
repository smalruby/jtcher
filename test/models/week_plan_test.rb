require "test_helper"

class WeekPlanTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  test "月曜から日曜までの 7 日。朝の問題を解いた日に印、来ていない日は数えない" do
    wednesday = Date.new(2026, 12, 16)
    q = Question.first
    travel_to wednesday.to_time.change(hour: 7) do
      s = @user.study_sessions.create!(kind: "morning", question_keys: [q.key], started_at: Time.current)
      Attempt.answer!(study_session: s, question: q, chosen: q.answer)
      week = WeekPlan.new(@user)
      assert_equal 7, week.days.size
      assert week.days[2].morning
      assert_not week.days[2].bath
      assert_equal 3, week.past_days.size
      assert_equal 5, week.missed
    end
  end
end
