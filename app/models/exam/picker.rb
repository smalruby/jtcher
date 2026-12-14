module Exam
  # 枠ごとに問題を選ぶ。まだ解いていない問題を先に、その中からでたらめに。同じ問題は 2 回出さない。
  class Picker
    def initialize(user, random: Random.new)
      @user = user
      @random = random
    end

    # weak: 見込みの低い枠の番号 => 足す問題の数(週テスト)
    def pick(per_slot:, extra: {})
      answered = Attempt.joins(:study_session).merge(@user.study_sessions.counted).distinct.pluck(:question_id)
      pool = Question.active.where(source: "book").to_a
      chosen = []
      Slot.ordered.each do |slot|
        candidates = pool.select { it.slot_numbers.include?(slot.number) } - chosen
        fresh, old = candidates.partition { !answered.include?(it.id) }
        chosen.concat((fresh.shuffle(random: @random) + old.shuffle(random: @random)).first(per_slot + extra.fetch(slot.number, 0)))
      end
      chosen
    end
  end
end
