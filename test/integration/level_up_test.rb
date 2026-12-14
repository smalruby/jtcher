require "test_helper"

class LevelUpTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "4 問正解して 12 pt になると、LV2 に上がったと知らせる" do
    post morning_path
    s = @user.study_sessions.last
    s.questions.first(4).each_with_index do |q, i|
      post study_session_attempts_path(s), params: {question_id: q.id, chosen: q.answer}, as: :turbo_stream
      if i < 3
        assert_no_match "jt-toast", response.body
      else
        assert_match %(<turbo-stream action="update" target="toast">), response.body
        assert_match "LV2 に上がりました", response.body
      end
    end
  end
end
