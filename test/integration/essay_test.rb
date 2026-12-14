require "test_helper"

class EssayTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "始める → 残す(足すだけ) → 書き終える → 講評を頼む文" do
    post essay_path
    s = @user.study_sessions.last
    assert_equal "essay", s.kind
    follow_redirect!
    assert_select "textarea", 2

    post study_session_essay_drafts_path(s), params: {drafts: {"1" => {theme: "テーマ1", body: "あいう"}, "2" => {theme: "", body: ""}}}, as: :turbo_stream
    assert_match %(<turbo-stream action="update" target="essay_saved">), response.body
    post study_session_essay_drafts_path(s), params: {drafts: {"1" => {theme: "テーマ1", body: "あいう えお"}, "2" => {theme: "テーマ2", body: "かき"}}, finish: "書き終える"}, as: :turbo_stream
    assert s.reload.ended?
    assert_equal 4, s.essay_drafts.count
    get study_session_path(s)
    assert_select "h2", text: /テーマ1/
    assert_select "[data-clipboard-text-value*=?]", "講評してください"
    assert_select "[data-clipboard-text-value*=?]", "5 字"
  end
end
