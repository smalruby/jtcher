require "test_helper"

# 章ごとの得意度と、「バランス」の出題(docs/adr/0014)
class MasteryTest < ActiveSupport::TestCase
  setup do
    ContentPack::Import.new(Rails.root.join("db/sample_content")).run!
    @user = users(:one)
  end

  def answer(question, chosen, confidence:, at: Time.current)
    s = @user.study_sessions.create!(kind: "morning", question_keys: [question.key], started_at: at)
    Attempt.answer!(study_session: s, question:, chosen:, confidence:, now: at)
  end

  test "判定に要る数は章の問題数の 6%(3〜5 問)。問題が少ない章はその数まで" do
    m = Mastery.new(@user)
    assert m.diagnosing?
    assert(m.entries.all? { it.needed == [3, Question.where(chapter_number: it.number).count].min })
  end

  test "得意度は自信があって正解した割合。自信なしの正解は得意に数えない" do
    q1, q2 = Question.where(chapter_number: 10).ordered.first(2)
    answer(q1, q1.answer, confidence: "sure")
    answer(q2, q2.answer, confidence: "sure")
    assert Mastery.new(@user)[10].strong?

    q9 = Question.where(chapter_number: 9).ordered.first(2)
    q9.each { answer(it, it.answer, confidence: "unknown") }
    assert_not Mastery.new(@user)[9].strong?
    assert(@user.study_sessions.flat_map(&:attempts).select { it.confidence == "unknown" }.all?(&:unsure?))
  end

  # 得意度と問題を作って、Plan だけを確かめる
  FakeQuestion = Struct.new(:key, :chapter_number, :position)
  FakeMastery = Struct.new(:entries, :diagnosing) do
    def diagnosing? = diagnosing
    def [](n) = entries.find { it.number == n }
  end

  def entry(number, score, answered: 3)
    Mastery::Entry.new(chapter: Chapter.find_by!(number:), answered:, needed: 3, score:)
  end

  def pool = (1..10).flat_map { |c| (1..20).map { |p| FakeQuestion.new("c#{c}-#{p}", c, p) } }

  test "判定期間は、足りない章から章ごとにまとめて出す" do
    entries = (1..10).map { entry(it, 0.5, answered: (it <= 8) ? 3 : 0) }
    picked = Morning::Plan.new(FakeMastery.new(entries, true), pool).pick(6)
    assert_equal [9, 9, 9, 10, 10, 10].sort, picked.map(&:chapter_number).sort
    assert_equal picked.map(&:chapter_number), ChapterOrder.group(picked).map(&:chapter_number)
  end

  test "判定のあとは得意な章を中心に、不得意な章も 1 問は混ぜる。得意が減ると不得意が増える" do
    entries = (1..10).map { entry(it, (it >= 8) ? 0.85 : 0.3) }
    plan = Morning::Plan.new(FakeMastery.new(entries, false), pool)
    picked = plan.pick(9)
    weak = picked.count { it.chapter_number <= 7 }
    assert_operator weak, :>=, 1
    assert_operator weak, :<=, 3
    assert_equal 1, plan.stage(9)

    only_weak = Morning::Plan.new(FakeMastery.new(entries, false), pool.select { it.chapter_number <= 7 })
    assert_equal 3, only_weak.stage(9)
    assert_equal 9, only_weak.pick(9).size
  end
end
