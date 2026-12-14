require "test_helper"

# 今日の復習: 朝の問題を解いたあと、間違えた問題だけを解き直す
class ReviewTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "朝の問題を解いたあとは、今日の復習が主になり、正解した問題ははじめから正解" do
    get root_path
    assert_select "button", text: "朝の問題を始める"

    post morning_path
    morning = @user.study_sessions.last
    q1, q2 = morning.questions.first(2)
    post study_session_attempts_path(morning), params: {question_id: q1.id, chosen: q1.answer}, as: :turbo_stream
    wrong = (Question::CHOICE_KEYS - [q2.answer]).first
    post study_session_attempts_path(morning), params: {question_id: q2.id, chosen: wrong}, as: :turbo_stream

    get root_path
    assert_select "button", text: "今日の復習を始める"
    assert_select "button", text: "新しい朝の問題に挑戦する"
    assert_select "button", text: "朝の問題を始める", count: 0

    post review_path
    review = @user.study_sessions.last
    assert_equal "review", review.kind
    assert_equal [q1.key, q2.key], review.question_keys
    follow_redirect!
    # 最初に出るのは間違えた問題で、前回の答えは × で押せない
    assert_select "button[disabled]", text: /前回の答え/
    assert_select "button[name=chosen][value=?]", wrong, count: 0
    assert_select "#session_tally a", text: "○"

    # 正解した問題を番号から開くと、はじめから正解
    get study_session_question_path(review, q1.key)
    assert_select ".jt-verdict-banner", text: /朝の問題で正解/

    post study_session_attempts_path(review), params: {question_id: q2.id, chosen: q2.answer}, as: :turbo_stream
    get study_session_current_question_path(review)
    assert_select "h2", text: "復習が終わりました"

    # 復習で正解しても、間隔反復の出番(3 日後)は消えない
    travel 3.days + 1.minute do
      assert_includes Morning::Picker.new(@user).due_reviews, q2
    end
  end
end
