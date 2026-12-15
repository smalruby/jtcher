require "test_helper"

# 朝の問題: Turbo Drive(始める・終える)、Turbo Frames(次の問題)、Turbo Streams(答え)
class MorningTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    sign_in_as users(:one)
  end

  test "始める → 答える(Turbo Stream で 3 か所)→ 次へ(Frame)→ 終える" do
    get root_path
    assert_select "turbo-frame#today_summary[src][loading=lazy]"
    get today_summary_path
    assert_select "turbo-frame#today_summary dt", text: "解いた"

    post morning_path
    s = StudySession.last
    assert_redirected_to study_session_path(s)
    follow_redirect!
    assert_select "turbo-frame#question button[name=chosen]", 4

    q = s.questions.first
    post study_session_attempts_path(s), params: {confidence: "unsure", question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_response :success
    assert_match %(<turbo-stream action="update" target="question">), response.body
    assert_match %(<turbo-stream action="replace" target="session_progress">), response.body
    assert_match %(<turbo-stream action="append" target="session_tally">), response.body
    assert_match "正解", response.body
    assert s.attempts.sole.unsure?

    # 同じ問題をもう一度送っても増えない
    post study_session_attempts_path(s), params: {confidence: "sure", question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_equal 1, s.attempts.count

    get study_session_current_question_path(s), headers: {"Turbo-Frame" => "question"}
    assert_select "turbo-frame#question", text: /#{Regexp.escape(s.questions.second.label)}/

    s.questions.drop(1).each { post study_session_attempts_path(s), params: {confidence: "sure", question_id: it.id, chosen: "ア"}, as: :turbo_stream }
    get study_session_current_question_path(s)
    assert_select "turbo-frame#question", text: /全部解きました/

    post study_session_end_path(s)
    assert_redirected_to root_path
    assert s.reload.ended?
  end

  test "ほかの人の勉強は見られない" do
    s = users(:two).study_sessions.create!(kind: "morning", question_keys: [], started_at: Time.current)
    get study_session_path(s)
    assert_response :not_found
  end
end
