require "test_helper"

# AI への要望: 種類ごとのテンプレートと、直近の流れ(docs/adr/0013)
class FeedbackTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = User.create!(email_address: "a@example.com", password: "password-123456", name: "a")
    post session_path, params: {email_address: "a@example.com", password: "password-123456"}
  end

  test "困ったときは、直近の流れ(解いた・開いた画面)に印を付けて残せる" do
    post morning_path
    morning = @user.study_sessions.last
    morning.questions.first(2).each { post study_session_attempts_path(morning), params: {confidence: "sure", question_id: it.id, chosen: it.answer}, as: :turbo_stream }
    get new_bath_path
    get root_path
    get passkeys_path
    # 先読みは残さない
    get notes_path, headers: {"X-Sec-Purpose" => "prefetch"}

    get new_feedback_path
    assert_select "legend", text: /直近 60 分の流れ/
    texts = css_select("fieldset label span:last-child").map(&:text)
    assert_includes texts, "朝の問題を始めた(#{morning.question_keys.size} 問)"
    assert_includes texts, "朝の問題: 1〜2 問目に答えた(2 問・正解 2)"
    assert_includes texts, "暗記カードの画面(カードのタブ)"
    assert_includes texts, "今日の画面"
    assert_not texts.any? { it.include?("ノート") }
    card_line = texts.index("暗記カードの画面(カードのタブ)")

    post feedbacks_path, params: {opened_at: Time.current.iso8601(6), picked: [card_line],
                                  feedback: {category: "trouble", reproducibility: "always", answers: {doing: "途中でカードのタブを押した", happened: "", expected: "再開したい"}}}, as: :turbo_stream
    assert_response :success
    assert_match "要望を残しました", response.body
    fb = @user.feedbacks.last
    assert_equal "途中でカードのタブを押した", fb.summary
    assert_equal ["暗記カードの画面(カードのタブ)"], fb.picked_timeline.pluck("text")
    assert_equal "always", fb.reproducibility
    assert fb.version.present?

    get new_feedback_path
    assert_select "#feedback_list li", text: /途中でカードのタブを押した/
  end

  test "何も書かないと残さない。種類を変えると枠の中だけ入れ替わる" do
    post feedbacks_path, params: {opened_at: Time.current.iso8601(6), feedback: {category: "request", answers: {where: "", want: ""}}}, as: :turbo_stream
    assert_response :unprocessable_content
    assert_match "どれか 1 つの欄に書いてください", response.body

    get new_feedback_path(category: "request"), headers: {"Turbo-Frame" => "feedback_form"}
    assert_select "turbo-frame#feedback_form label", text: "こうしてほしい(理由も一緒に)"
    assert_select "turbo-frame#feedback_form label", text: "理由", count: 0
    assert_select "h1", count: 0
  end

  test "問題の解説の下から、内容のまちがいを問題の番号付きで残せる(画像も)" do
    post morning_path
    morning = @user.study_sessions.last
    q = morning.questions.first
    post study_session_attempts_path(morning), params: {confidence: "sure", question_id: q.id, chosen: q.answer}, as: :turbo_stream
    assert_select_in_body = Nokogiri::HTML(response.body)
    href = new_feedback_path(category: "content", question: q.key)
    assert assert_select_in_body.css("template a[href='#{href}']").any? || response.body.include?(href.gsub("&", "&amp;"))

    get href
    assert_select "p", text: /対象の問題: #{q.label}/
    image = Rack::Test::UploadedFile.new(Rails.public_path.join("icon.png"), "image/png")
    post feedbacks_path, params: {opened_at: Time.current.iso8601(6), feedback: {category: "content", question_id: q.id, screenshot: image, answers: {where: "解説の年号", correct: "", basis: ""}}}
    fb = @user.feedbacks.last
    assert_equal q, fb.question
    assert fb.screenshot.attached?
    assert_empty fb.timeline
  end
end
