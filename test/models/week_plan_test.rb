require "test_helper"

class WeekPlanTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  test "月曜から日曜までの 7 日のポイントと、あと獲得できるポイント(足りないことは数えない)" do
    wednesday = Date.new(2026, 12, 16)
    q = Question.first
    travel_to wednesday.to_time.change(hour: 7) do
      before = WeekPlan.new(@user).available
      s = @user.study_sessions.create!(kind: "morning", question_keys: [q.key], started_at: Time.current)
      Attempt.answer!(study_session: s, question: q, chosen: q.answer)
      week = WeekPlan.new(@user)
      assert_equal 7, week.days.size
      assert_equal 3, week.days[2].points
      assert_equal 3, week.earned
      # 朝の問題を始めたので、今日の朝の分は「獲得できる」から外れる。木〜日の 4 日分と週テストは残る
      assert_equal before - WeekPlan::MORNING, week.available
      assert_operator week.available, :>=, 4 * WeekPlan::MORNING + WeekPlan::WEEKLY_TEST
    end
  end
end
