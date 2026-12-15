require "test_helper"

# 自信を選んでから答える・章ごとにまとめて出す・理解度チェック(docs/adr/0014)
class MasteryFlowTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "朝の問題は、自信を選ぶまで選択肢が押せず、選ばずに送っても記録しない" do
    get root_path
    assert_select "p", text: /得意・不得意を判定中/
    post morning_path
    s = @user.study_sessions.last
    follow_redirect!
    assert_select "input[type=radio][name=confidence]", 3
    assert_select "button[name=chosen][disabled]", 4

    q = s.questions.first
    post study_session_attempts_path(s), params: {question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_empty s.attempts.reload

    post study_session_attempts_path(s), params: {question_id: q.id, chosen: q.answer, confidence: "unknown"}, as: :turbo_stream
    a = s.attempts.reload.sole
    assert_equal "unknown", a.confidence
    assert a.unsure?
  end

  test "朝の問題は章ごとにまとまって出る" do
    post morning_path
    chapters = @user.study_sessions.last.questions.map(&:chapter_number)
    # 同じ章が離れて 2 回出てこない
    assert_equal chapters.uniq.size, chapters.chunk_while { |a, b| a == b }.to_a.size
  end

  test "理解度チェックは各章 2 問で、自信を選んで答え、提出すると得意度に数える" do
    post exam_path, params: {kind: "check"}
    s = @user.study_sessions.last
    assert_equal "check", s.kind
    assert_equal 30, s.time_limit_minutes
    by_chapter = s.questions.group_by(&:chapter_number)
    assert(by_chapter.values.all? { it.size <= 2 })
    follow_redirect!
    assert_select "input[type=radio][name=confidence]", 3

    q = s.questions.first
    post study_session_exam_answers_path(s), params: {question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_empty s.exam_answers.reload
    post study_session_exam_answers_path(s), params: {question_id: q.id, chosen: q.answer, confidence: "sure"}, as: :turbo_stream
    post study_session_submission_path(s)
    assert_equal "sure", s.attempts.reload.sole.confidence
    assert_equal 1, Mastery.new(@user)[q.chapter_number].answered

    get reflection_path
    assert_select "[aria-label=章ごとの得意・不得意] span", text: /第#{q.chapter_number}章/
  end

  test "模試は自信を選ばずに答えられる" do
    post exam_path, params: {kind: "mock"}
    s = @user.study_sessions.last
    q = s.questions.first
    post study_session_exam_answers_path(s), params: {question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_equal 1, s.exam_answers.reload.size
  end
end
