require "test_helper"

class LevelUpTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "4 問正解して 12 pt になると、Lv2 に上がったと知らせる" do
    post morning_path
    s = @user.study_sessions.last
    s.questions.first(4).each_with_index do |q, i|
      post study_session_attempts_path(s), params: {confidence: "sure", question_id: q.id, chosen: q.answer}, as: :turbo_stream
      if i < 3
        assert_no_match "jt-toast", response.body
      else
        assert_match %(<turbo-stream action="update" target="toast">), response.body
        assert_match "Lv2 に上がりました", response.body
      end
    end
  end

  test "レベルが上がってからはじめて今日の画面に来たときだけ、演出する。表示は Lv と「あと N pt」" do
    get root_path
    assert_select "#level_badge_today b", text: "Lv1"
    assert_select "#level_badge_today", text: /あと 12 pt/
    assert_select ".jt-level-up-note", count: 0

    post morning_path
    s = @user.study_sessions.last
    s.questions.first(4).each { post study_session_attempts_path(s), params: {confidence: "sure", question_id: it.id, chosen: it.answer}, as: :turbo_stream }

    # 先読みでは、見たことにしない
    get root_path, headers: {"X-Sec-Purpose" => "prefetch"}
    get root_path
    assert_select "#level_badge_today b.jt-level-up", text: "Lv2"
    assert_select "#level_badge_today .jt-level-up-note", text: /Lv1 → Lv2/
    get root_path
    assert_select ".jt-level-up-note", count: 0
  end
end
