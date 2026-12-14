require "test_helper"

# 風呂の暗記カード: Turbo Frames(card)、Turbo Streams(覚えた・まだ・戻す で 3 か所)
class BathTest < ActionDispatch::IntegrationTest
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    sign_in_as users(:one)
  end

  test "始める → まだ → 覚えた → 戻す → 最後に「まだ」のカードがもう一度出る → 終える" do
    post bath_path
    s = StudySession.last
    assert_equal "bath", s.kind
    assert_equal Card.count, s.card_keys.size
    follow_redirect!
    assert_select ".jt-bath turbo-frame#card label", text: /#{Regexp.escape(s.cards.first.front)}/
    assert_select "#bath_status", text: /1周目 あと\s*#{Card.count}\s*枚\s*・\s*覚えた\s*0\s*\/\s*#{Card.count}/
    assert_select "[data-controller=reveal-timer] [data-reveal-timer-target=toggle]"

    first, second = s.cards.first(2)
    post study_session_card_reviews_path(s), params: {card_id: first.id, result: "forgot"}, as: :turbo_stream
    assert_match %(<turbo-stream action="update" target="card">), response.body
    assert_match %(<turbo-stream action="replace" target="bath_status">), response.body
    assert_match %(<turbo-stream action="replace" target="bath_undo">), response.body
    assert_match second.front, response.body
    # 「まだ」でも 1 周目の「あと」は減る
    assert_match(/1周目 あと\s*<b[^>]*>#{Card.count - 1}<\/b>/, response.body)

    post study_session_card_reviews_path(s), params: {card_id: second.id, result: "remembered"}, as: :turbo_stream
    last = s.card_reviews.order(:id).last
    post study_session_card_review_cancellation_path(s, last), as: :turbo_stream
    assert_match second.front, response.body
    assert last.reload.cancellation

    s.cards.drop(1).each { post study_session_card_reviews_path(s), params: {card_id: it.id, result: "remembered"}, as: :turbo_stream }
    assert_match first.front, response.body # 「まだ」だったカードがもう一度
    assert_match(/もう一度\s*<b[^>]*>1<\/b>/, response.body)
    post study_session_card_reviews_path(s), params: {card_id: first.id, result: "remembered"}, as: :turbo_stream
    assert_match "今日の分は終わりです", response.body

    post study_session_end_path(s)
    assert_redirected_to root_path
  end

  test "ほかの人の記録は取り消せない" do
    other = users(:two).study_sessions.create!(kind: "bath", card_keys: [Card.first.key], started_at: Time.current)
    r = CardReview.record!(study_session: other, card: Card.first, result: "forgot")
    post study_session_card_review_cancellation_path(other, r), as: :turbo_stream
    assert_response :not_found
    assert_nil r.reload.cancellation
  end
end
