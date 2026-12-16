require "test_helper"

# 今日の復習: 朝の問題を解いたあと、間違えた問題だけを解き直す
class ReviewTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "朝の問題を解いたあとは済みになり、今日の復習は控えめな入口。正解した問題ははじめから正解" do
    get root_path
    assert_select "button", text: "朝の問題を始める"

    post morning_path
    morning = @user.study_sessions.last
    q1, q2 = morning.questions.first(2)
    post study_session_attempts_path(morning), params: {confidence: "sure", question_id: q1.id, chosen: q1.answer}, as: :turbo_stream
    wrong = (Question::CHOICE_KEYS - [q2.answer]).first
    post study_session_attempts_path(morning), params: {confidence: "sure", question_id: q2.id, chosen: wrong}, as: :turbo_stream
    post study_session_end_path(morning)

    get root_path
    assert_select ".jt-card--done.jt-card--done-now .jt-badge--success", text: "✦朝の問題 済み"
    # 復習は主ボタンにしない(やっていないことを強調しない。docs/adr/0016)
    assert_select "button.jt-btn:not(.jt-btn--primary)", text: "今日の復習をする"
    assert_select "button", text: "新しい朝の問題に挑戦する"
    assert_select "button", text: "朝の問題を始める", count: 0

    post review_path
    review = @user.study_sessions.last
    assert_equal "review", review.kind
    assert_equal [q1.key, q2.key], review.question_keys
    follow_redirect!
    # 1 問目から順に見直す。正解した問題ははじめから正解で、解説を見られる。「次へ」は順番で次の問題
    assert_select ".jt-verdict-banner", text: /朝の問題で正解/
    assert_select "#session_tally a", text: "○"
    assert_select "a[href=?]", study_session_question_path(review, q2.key), text: /次へ/

    # 間違えた問題は、前回の答えが × で押せない
    get study_session_question_path(review, q2.key)
    assert_select "button[disabled]", text: /前回の答え/
    assert_select "button[name=chosen][value=?]", wrong, count: 0

    post study_session_attempts_path(review), params: {confidence: "sure", question_id: q2.id, chosen: q2.answer}, as: :turbo_stream
    get study_session_current_question_path(review)
    assert_select "h2", text: "復習が終わりました"

    # 復習で正解しても、間隔反復の出番(3 日後)は消えない
    travel 3.days + 1.minute do
      assert_includes Morning::Picker.new(@user).due_reviews, q2
    end
  end

  test "全部正解でも、今日の問題を 1 問目から見直せる" do
    post morning_path
    morning = @user.study_sessions.last
    q1, q2 = morning.questions.first(2)
    [q1, q2].each { post study_session_attempts_path(morning), params: {confidence: "sure", question_id: it.id, chosen: it.answer}, as: :turbo_stream }
    post study_session_end_path(morning)

    get root_path
    assert_select "button", text: "今日の問題を見直す"
    post review_path
    review = @user.study_sessions.last
    follow_redirect!
    assert_select "#session_progress", text: /見直し 2 問/
    assert_select ".jt-verdict-banner", text: /朝の問題で正解/
    assert_select ".jt-badge", text: q1.label
    get study_session_question_path(review, q2.key)
    assert_select "a[href=?]", study_session_current_question_path(review), text: /次へ/
    get study_session_current_question_path(review)
    assert_select "h2", text: "見直しが終わりました"
    assert_select "a", text: "もう一度 1 問目から見直す"
  end

  test "朝の問題を途中でやめたら、続きから解くか、ここまでで終えるかを選べる" do
    post morning_path
    morning = @user.study_sessions.last
    q1 = morning.questions.first
    post study_session_attempts_path(morning), params: {confidence: "sure", question_id: q1.id, chosen: q1.answer}, as: :turbo_stream

    # 下のタブで暗記カードへ移ってから、今日の画面に戻る
    get new_bath_path
    get root_path
    assert_select "h2", text: "朝の問題の続き"
    assert_select "a[href=?]", study_session_path(morning), text: /続きから解く/
    # 残りの数ではなく、解いた数を淡く添える
    assert_select "a[href=?] span", study_session_path(morning), text: %r{\A\d+ / \d+ 問\z}
    assert_select "button", text: "今日の復習をする", count: 0
    # 「問題」のタブも続きへ
    get new_morning_path
    assert_redirected_to study_session_path(morning)

    post study_session_end_path(morning)
    get root_path
    assert_select "h2", text: "朝の問題の続き", count: 0
    assert_select "button", text: "今日の問題を見直す"
  end
end
