require "test_helper"

class PointsTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  test "解くと 1、正解で 2 足す。カードはめくると 1、覚えたで 2 足す。1 回の中で同じカードは最初の 1 回だけ" do
    q = Question.first
    s = @user.study_sessions.create!(kind: "morning", question_keys: [q.key], started_at: Time.current)
    Attempt.answer!(study_session: s, question: q, chosen: q.answer)
    assert_equal 3, Points.new(@user).total

    card = Card.first
    b = @user.study_sessions.create!(kind: "bath", card_keys: [card.key], started_at: Time.current)
    CardReview.record!(study_session: b, card:, result: "forgot")
    CardReview.record!(study_session: b, card:, result: "remembered")
    assert_equal 4, Points.new(@user).total

    week = WeekPlan.new(@user)
    assert_equal 4, week.earned
    assert_operator week.available, :>, 0
  end
end
