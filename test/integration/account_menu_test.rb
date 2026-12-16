require "test_helper"

# アカウントのメニュー(要望 #4): スマホは今日の画面の右上、PC は左のメニューの下。popover で開く
class AccountMenuTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    sign_in_as users(:one)
  end

  test "今日の画面の右上と左のメニューに、設定・要望・ログアウトのメニューがある。文字だけの「設定」リンクはない" do
    get root_path
    %w[account_menu_today account_menu_rail].each do |id|
      assert_select "button[popovertarget=#{id}]"
      assert_select "##{id}[popover]" do
        assert_select "a[href='#{passkeys_path}']", text: /設定/
        assert_select "a[href='#{new_feedback_path}']", text: /AI への要望を書く/
        assert_select "form[action='#{session_path}'] input[name=_method][value=delete]"
        assert_select "form[action='#{session_path}'] button", text: /ログアウト/
      end
    end
    assert_select ".jt-page-head > a", text: "設定", count: 0
  end

  test "AI への要望とログアウトの入口はユーザーメニューだけ。設定の画面には出さない" do
    get passkeys_path
    assert_select "main a[href='#{new_feedback_path}']", count: 0
    assert_select "main form[action='#{session_path}']", count: 0
  end

  test "メニューからログアウトできる" do
    delete session_path
    get root_path
    assert_redirected_to new_session_path
  end
end
