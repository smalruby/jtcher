require "test_helper"

class ExamTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "模試: 始める → 選ぶ・選び直す → 番号から開く → 提出 → 結果" do
    get new_exam_path
    assert_select "button", text: "模試を始める"

    post exam_path, params: {kind: "mock"}
    s = @user.study_sessions.last
    assert_equal "mock", s.kind
    assert_equal 70, s.time_limit_minutes
    assert_equal s.question_keys.uniq, s.question_keys
    follow_redirect!
    assert_select "#exam_nav a", s.question_keys.size
    assert_select "[data-controller=exam-timer]"

    q1, q2 = s.questions.first(2)
    wrong = (Question::CHOICE_KEYS - [q1.answer]).first
    post study_session_exam_answers_path(s), params: {question_id: q1.id, chosen: wrong}, as: :turbo_stream
    assert_match %(<turbo-stream action="update" target="question">), response.body
    assert_match %(<turbo-stream action="replace" target="exam_count">), response.body
    post study_session_exam_answers_path(s), params: {question_id: q1.id, chosen: q1.answer}, as: :turbo_stream
    assert_select "button.jt-choice--chosen[value=?]", q1.answer
    assert_equal 0, s.attempts.count # 提出するまでは記録しない

    get study_session_question_path(s, q2.key)
    assert_select "turbo-frame#question .jt-badge", text: /第 2 問/

    post study_session_submission_path(s)
    assert s.reload.ended?
    assert_equal 1, s.attempts.count
    assert s.attempts.first.correct?
    follow_redirect!
    assert_select "h1", text: /結果/
    assert_select "[data-controller=clipboard][data-clipboard-text-value*=?]", "1 / #{s.question_keys.size}"

    # 提出したあとは選べない
    post study_session_exam_answers_path(s), params: {question_id: q2.id, chosen: "ア"}, as: :turbo_stream
    assert_equal 0, s.exam_answers.where(question: q2).count
  end

  test "週テスト: 20 の枠から 1 問ずつと、弱い枠から多めに。105 分" do
    post exam_path, params: {kind: "weekly_test"}
    s = @user.study_sessions.last
    assert_equal "weekly_test", s.kind
    assert_equal 105, s.time_limit_minutes
    one_each = Exam::Picker.new(@user).pick(per_slot: 1).size
    assert_operator s.question_keys.size, :>=, one_each
    assert_equal s.question_keys.uniq, s.question_keys
  end
end
