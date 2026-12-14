require "test_helper"

class MorningPickerTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
    @user.update!(course: "sequential") # 順番の設定は course_test.rb で確かめる
  end

  def answer(question, chosen, at:)
    s = @user.study_sessions.create!(kind: "morning", question_keys: [question.key], started_at: at)
    Attempt.answer!(study_session: s, question:, chosen:, now: at)
  end

  test "はじめは設定した順(ここでは問題集の順)に 9 問" do
    assert_equal Question.ordered.first(9).map(&:key), Morning::Picker.new(@user).pick.map(&:key)
  end

  test "間違えた問題は 3 日たつと先頭に出る。2 回目は 10 日後" do
    q = Question.ordered.first
    wrong = (Question::CHOICE_KEYS - [q.answer]).first
    answer(q, wrong, at: 4.days.ago)
    assert_equal q, Morning::Picker.new(@user).pick.first
    answer(q, wrong, at: 4.days.ago)
    assert_not_includes Morning::Picker.new(@user).due_reviews, q
    assert_includes Morning::Picker.new(@user, now: 7.days.from_now).due_reviews, q
  end

  test "正解した問題は出ない" do
    q = Question.ordered.first
    answer(q, q.answer, at: 1.day.ago)
    assert_not_includes Morning::Picker.new(@user).pick, q
  end
end
