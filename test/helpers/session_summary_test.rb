require "test_helper"

# 最近の勉強の数字(ApplicationHelper#session_summary)。暗記カードに「問」を出さない
class SessionSummaryTest < ActionView::TestCase
  tests ApplicationHelper

  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  test "暗記カードと見返しは、めくったカードの枚数(何周しても 1 枚)" do
    cards = Card.ordered.first(3)
    %w[bath bath_review].each do |kind|
      s = @user.study_sessions.create!(kind:, card_keys: cards.map(&:key), started_at: Time.current)
      CardReview.record!(study_session: s, card: cards.first, result: "forgot")
      CardReview.record!(study_session: s, card: cards.first, result: "remembered")
      assert_equal "1 / 3 枚", session_summary(s)
    end
  end

  test "論述は書いた問題の数、問題は正解 / 解いた問題" do
    essay = @user.study_sessions.create!(kind: "essay", question_keys: [], started_at: Time.current)
    assert_equal "0 / #{Essay::COUNT} 問 書いた", session_summary(essay)
    morning = @user.study_sessions.create!(kind: "morning", question_keys: [Question.first.key], started_at: Time.current)
    assert_equal "0 / 0 問", session_summary(morning)
  end
end
