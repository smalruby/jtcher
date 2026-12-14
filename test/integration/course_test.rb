require "test_helper"

class CourseSettingTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "設定で出題の順番を変えると、枠の中だけ描き直す" do
    get passkeys_path
    assert_select "turbo-frame#course input[type=radio][value=balanced][checked]"
    patch course_path, params: {course: "info_first"}
    assert_select "turbo-frame#course", text: /保存しました/
    assert_equal "info_first", @user.reload.course
  end
end
