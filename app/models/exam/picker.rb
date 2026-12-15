module Exam
  # 枠ごとに問題を選ぶ。まだ解いていない問題を先に、その中からでたらめに。同じ問題は 2 回出さない。
  class Picker
    def initialize(user, random: Random.new)
      @user = user
      @random = random
    end

    # weak: 見込みの低い枠の番号 => 足す問題の数(週テスト)
    def pick(per_slot:, extra: {})
      chosen = []
      Slot.ordered.each do |slot|
        candidates = pool.select { it.slot_numbers.include?(slot.number) } - chosen
        chosen.concat(fresh_first(candidates).first(per_slot + extra.fetch(slot.number, 0)))
      end
      chosen
    end

    # 章ごとに per_chapter 問(理解度チェック)。章ごとにまとめて並べる
    def pick_per_chapter(per_chapter)
      pool.group_by(&:chapter_number).sort.flat_map { |_, qs| fresh_first(qs).first(per_chapter) }
    end

    private

    def pool = @pool ||= Question.active.where(source: "book").to_a
    def answered = @answered ||= Attempt.joins(:study_session).merge(@user.study_sessions.counted).distinct.pluck(:question_id)

    def fresh_first(candidates)
      fresh, old = candidates.partition { !answered.include?(it.id) }
      fresh.shuffle(random: @random) + old.shuffle(random: @random)
    end
  end
end
