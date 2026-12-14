require "test_helper"

class PassMeterTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  test "記録がないときは、はじめの見込みから" do
    meter = PassMeter.new(@user)
    assert_equal 20, meter.slots.size
    assert_in_delta Slot.sum(:prior), meter.expected_score, 1e-9
    assert_in_delta 1.0, meter.distribution.sum, 1e-9
    assert_equal 21, meter.distribution.size
  end

  test "正解が増えるとその枠の見込みが上がり、古い記録ほど軽い" do
    q = Question.find_by!(key: "sample-001")
    slot = q.slot_numbers.first
    before = PassMeter.new(@user).slots.find { it.slot.number == slot }.probability
    s = @user.study_sessions.create!(kind: "morning", question_keys: [q.key], started_at: Time.current)
    Attempt.answer!(study_session: s, question: q, chosen: q.answer)
    after = PassMeter.new(@user).slots.find { it.slot.number == slot }
    assert_operator after.probability, :>, before
    assert_equal 1, after.attempts

    later = PassMeter.new(@user, now: 60.days.from_now).slots.find { it.slot.number == slot }.probability
    assert_operator later, :<, after.probability
  end

  test "全部の見込みが 1 なら合格率は 1" do
    meter = PassMeter.new(@user)
    meter.instance_variable_set(:@slots, meter.slots.map { it.with(probability: 1.0) })
    assert_in_delta 1.0, meter.probability, 1e-9
    assert_in_delta 20.0, meter.expected_score, 1e-9
  end

  test "見込みは 1 日 1 回残す" do
    assert PassEstimate.record_daily!(@user)
    assert_no_difference -> { PassEstimate.count } do
      PassEstimate.record_daily!(@user)
    end
    assert_equal 20, PassEstimate.last.by_slot.size
  end
end
