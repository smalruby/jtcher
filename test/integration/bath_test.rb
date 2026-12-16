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
    assert_match(/2周目 あと\s*<b[^>]*>1<\/b>/, response.body)
    post study_session_card_reviews_path(s), params: {card_id: first.id, result: "remembered"}, as: :turbo_stream
    assert_match "今日の分は終わりです", response.body

    post study_session_end_path(s)
    assert_redirected_to root_path
    follow_redirect!
    # 終えた知らせはトーストで、めくった枚数・覚えた枚数・もらったポイントを出す(問題の数は出さない)
    assert_select "#toast .jt-toast", text: /今日の暗記カードを終えました\s*#{Card.count} 枚めくって、覚えた #{Card.count} 枚・\+\d+ pt/
    assert_select ".jt-flash", count: 0
    assert_no_match "問中", response.body
    # 今日の出番を全部めくったので、今日の画面では「済み」。始めるボタンは出さず、見返しだけ
    assert_select ".jt-badge--success", text: "✦暗記カード 済み"
    assert_select "h2", text: "今日の暗記カード"
    assert_select "form[action='#{bath_path}']", count: 0
    # 終えたばかりのときだけ、済みの演出を 1 回する(docs/adr/0016)
    assert_select ".jt-card--done.jt-card--done-now h2", text: "今日の暗記カード"
    get root_path
    assert_select ".jt-card--done h2", text: "今日の暗記カード"
    assert_select ".jt-card--done-now", count: 0
    # 朝の問題はまだなので、「ぜんぶ済み」は出さない
    assert_no_match "ぜんぶ済みました", response.body
  end

  test "ほかの人の記録は取り消せない" do
    other = users(:two).study_sessions.create!(kind: "bath", card_keys: [Card.first.key], started_at: Time.current)
    r = CardReview.record!(study_session: other, card: Card.first, result: "forgot")
    post study_session_card_review_cancellation_path(other, r), as: :turbo_stream
    assert_response :not_found
    assert_nil r.reload.cancellation
  end

  test "2 周目からは「まだ」のカードだけを順に回す(同じカードが続かない)" do
    post bath_path
    s = StudySession.last
    a, b, *rest = s.cards
    post study_session_card_reviews_path(s), params: {card_id: a.id, result: "forgot"}, as: :turbo_stream
    post study_session_card_reviews_path(s), params: {card_id: b.id, result: "forgot"}, as: :turbo_stream
    rest.each { post study_session_card_reviews_path(s), params: {card_id: it.id, result: "remembered"}, as: :turbo_stream }
    assert_equal [2, a], [s.reload.round, s.next_card]
    post study_session_card_reviews_path(s), params: {card_id: a.id, result: "forgot"}, as: :turbo_stream
    assert_equal [2, b], [StudySession.find(s.id).round, StudySession.find(s.id).next_card]
    post study_session_card_reviews_path(s), params: {card_id: b.id, result: "remembered"}, as: :turbo_stream
    s = StudySession.find(s.id)
    assert_equal [3, a], [s.round, s.next_card]
  end

  test "風呂の暗記カードは 3 周まで。残った「まだ」は明日に回す" do
    post bath_path
    s = StudySession.last
    a, *rest = s.cards
    post study_session_card_reviews_path(s), params: {card_id: a.id, result: "forgot"}, as: :turbo_stream
    rest.each { post study_session_card_reviews_path(s), params: {card_id: it.id, result: "remembered"}, as: :turbo_stream }
    2.times { post study_session_card_reviews_path(s), params: {card_id: a.id, result: "forgot"}, as: :turbo_stream }
    s = StudySession.find(s.id)
    assert_nil s.next_card
    assert s.rounds_used_up?
    assert_match "明日また出ます", response.body
    assert_match "今日はここまで", response.body
  end

  test "今日のカードを見返す: 既定は「覚えた」をとばす。出番には数えない" do
    post bath_path
    s = StudySession.last
    a, *rest = s.cards
    post study_session_card_reviews_path(s), params: {card_id: a.id, result: "forgot"}, as: :turbo_stream
    rest.each { post study_session_card_reviews_path(s), params: {card_id: it.id, result: "remembered"}, as: :turbo_stream }
    before = Cards::Schedule.new(User.last).states.map(&:box)

    get root_path
    assert_select "input[type=checkbox][name=skip_remembered][checked]"
    post bath_review_path, params: {skip_remembered: "1"}
    review = StudySession.last
    assert_equal "bath_review", review.kind
    assert_equal [a.key], review.card_keys

    post bath_review_path, params: {skip_remembered: "0"}
    assert_equal [a.key] + rest.map(&:key), StudySession.last.card_keys.first(1) + StudySession.last.card_keys.drop(1).sort_by { s.card_keys.index(it) }

    post study_session_card_reviews_path(review), params: {card_id: a.id, result: "remembered"}, as: :turbo_stream
    assert_equal before, Cards::Schedule.new(User.last).states.map(&:box)
  end
end
