require "test_helper"

class CardsScheduleTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
    @card = Card.ordered.first
  end

  def review(result, at:, card: @card)
    s = @user.study_sessions.create!(kind: "bath", card_keys: [card.key], started_at: at)
    CardReview.record!(study_session: s, card:, result:, now: at)
  end

  def state(now: Time.current) = Cards::Schedule.new(@user, now:).states.find { it.card == @card }

  test "はじめは新しいカード。今日の山に新しいカードとして入る" do
    assert state.new?
    assert_equal Card.ordered.map(&:key), Cards::Schedule.new(@user).deck.map(&:key)
  end

  test "覚えたで箱が上がり、出番が 1・3・7 日後と延びる。まだで箱 1 に戻る" do
    review("remembered", at: Time.zone.parse("2027-01-01 21:00"))
    assert_equal 1, state.box
    assert_equal Time.zone.parse("2027-01-02"), state.due_at
    review("remembered", at: Time.zone.parse("2027-01-02 21:00"))
    assert_equal 2, state.box
    assert_equal Time.zone.parse("2027-01-05"), state.due_at
    review("forgot", at: Time.zone.parse("2027-01-05 21:00"))
    assert_equal 1, state.box
  end

  test "1 回の勉強の中では最初の 1 回だけ数える。取り消した記録は数えない" do
    s = @user.study_sessions.create!(kind: "bath", card_keys: [@card.key], started_at: 1.hour.ago)
    first = CardReview.record!(study_session: s, card: @card, result: "forgot", now: 50.minutes.ago)
    CardReview.record!(study_session: s, card: @card, result: "remembered", now: 40.minutes.ago)
    assert_equal 1, state.box
    first.cancel!
    assert_equal 1, state.box # 残った「覚えた」1 回で箱 1
    assert_equal 1, CardReview.count - CardReview.effective.count
  end

  test "新しいカードは 1 日 20 枚まで(今日始めた分を引く)" do
    stub_const(Cards::Schedule, :NEW_PER_DAY, 2) do
      review("remembered", at: 1.minute.ago)
      assert_equal 1, Cards::Schedule.new(@user).new_today_left
    end
  end

  private

  def stub_const(mod, name, value)
    old = mod.const_get(name)
    mod.send(:remove_const, name)
    mod.const_set(name, value)
    yield
  ensure
    mod.send(:remove_const, name)
    mod.const_set(name, old)
  end

  test "今日の出番のカードは章ごとにまとまる" do
    chapters = Cards::Schedule.new(@user).deck.map(&:chapter_number)
    assert_equal chapters.uniq.size, chapters.chunk_while { |a, b| a == b }.to_a.size
  end
end
