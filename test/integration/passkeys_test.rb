require "test_helper"
require "webauthn/fake_client"

# パスキー。WebAuthn::FakeClient(作り物の端末)で登録とログインの往復を確かめる。実機は人と確かめる。
class PasskeysTest < ActionDispatch::IntegrationTest
  ORIGIN = "http://www.example.com"

  setup { @client = WebAuthn::FakeClient.new(ORIGIN) }

  def sign_in_with_password
    post session_path, params: {email_address: users(:one).email_address, password: "password"}
  end

  def register_passkey(name: "この Mac")
    post registration_options_passkeys_path, as: :json
    challenge = response.parsed_body["challenge"]
    post passkeys_path, params: {credential: @client.create(challenge:, user_verified: true), name:}, as: :json
    response.parsed_body
  end

  test "足す → ログアウト → パスキーでログイン" do
    sign_in_with_password
    assert register_passkey["ok"]
    pk = users(:one).passkeys.sole
    assert_equal "この Mac", pk.name

    delete session_path
    post options_passkey_session_path, as: :json
    post passkey_session_path, params: {credential: @client.get(challenge: response.parsed_body["challenge"], user_verified: true)}, as: :json
    assert response.parsed_body["ok"]
    assert pk.reload.last_used_at
    get root_path
    assert_response :success
  end

  test "消すと Turbo Stream で行を消してお知らせを出す" do
    sign_in_with_password
    register_passkey
    pk = users(:one).passkeys.sole
    delete passkey_path(pk), as: :turbo_stream
    assert_response :success
    assert_match %(<turbo-stream action="remove" target="passkey_#{pk.id}">), response.body
    assert_match %(target="flash"), response.body
    assert_not Passkey.exists?(pk.id)
  end

  test "ログインから 10 分を過ぎたら、足す前に確かめ直す" do
    sign_in_with_password
    travel 11.minutes do
      post registration_options_passkeys_path, as: :json
      assert_response :forbidden
      post verify_password_passkeys_path, params: {password: "password"}
      post registration_options_passkeys_path, as: :json
      assert_response :success
    end
  end

  test "ログインしていなければ、どの画面もログインへ" do
    get root_path
    assert_redirected_to new_session_path
    get new_morning_path
    assert_redirected_to new_session_path
  end
end
