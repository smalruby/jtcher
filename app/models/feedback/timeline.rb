# AI への要望に付ける「直近の流れ」。記録(始めた・答えた・めくった・終えた)と、画面を開いた記録を時刻の順に並べ、
# 続けて同じことをした行はまとめる。行は {at, until, text, ref} の Hash(JSON にして Feedback に残す)。
class Feedback::Timeline
  WINDOW = 60.minutes

  Event = Data.define(:at, :kind, :group, :data)

  def initialize(user, until_at: Time.current)
    @user = user
    @until = until_at
    @since = until_at - WINDOW
  end

  def lines
    events.sort_by(&:at).chunk_while { |a, b| a.group && a.group == b.group }.map { line(it) }
  end

  private

  def range = @since..@until
  def sessions = @user.study_sessions

  def events
    started + ended + answered + flipped + chosen + visited
  end

  def started
    sessions.where(started_at: range).map do |s|
      size = s.cards? ? "#{s.card_keys.size} 枚" : "#{s.question_keys.size} 問"
      Event.new(s.started_at, :start, nil, {session: s, text: "#{s.kind_label}を始めた(#{size})"})
    end
  end

  def ended
    StudySession::End.where(study_session: sessions, ended_at: range).includes(:study_session).map do |e|
      Event.new(e.ended_at, :end, nil, {session: e.study_session, text: "#{e.study_session.kind_label}を終えた"})
    end
  end

  def answered
    Attempt.where(study_session: sessions, answered_at: range).includes(:study_session, :question).map do |a|
      Event.new(a.answered_at, :attempt, [:attempt, a.study_session_id], {session: a.study_session, attempt: a})
    end
  end

  def flipped
    CardReview.effective.where(study_session: sessions, reviewed_at: range).includes(:study_session).map do |r|
      Event.new(r.reviewed_at, :card, [:card, r.study_session_id], {session: r.study_session, review: r})
    end
  end

  def chosen
    ExamAnswer.where(study_session: sessions, answered_at: range).includes(:study_session).map do |a|
      Event.new(a.answered_at, :exam, [:exam, a.study_session_id], {session: a.study_session, answer: a})
    end
  end

  def visited
    @user.page_visits.where(visited_at: range).order(:visited_at, :id).map do |v|
      label = Feedback::PathLabel.new(v.path, @user).to_s
      Event.new(v.visited_at, :visit, [:visit, label], {text: label + (v.frame ? "(枠の中)" : ""), path: v.path})
    end
  end

  def line(chunk)
    first, last = chunk.first, chunk.last
    {"at" => first.at.iso8601, "until" => (last.at.iso8601 if chunk.size > 1), "text" => text(chunk), "ref" => ref(first)}
  end

  def text(chunk)
    e = chunk.first
    s = e.data[:session]
    case e.kind
    when :attempt
      numbers = chunk.map { s.question_keys.index(it.data[:attempt].question.key).to_i + 1 }
      "#{s.kind_label}: #{ranges(numbers)} 問目に答えた(#{chunk.size} 問・正解 #{chunk.count { it.data[:attempt].correct? }})"
    when :card
      "#{s.kind_label}: #{chunk.size} 枚めくった(覚えた #{chunk.count { it.data[:review].remembered? }}・まだ #{chunk.count { !it.data[:review].remembered? }})"
    when :exam
      "#{s.kind_label}: #{chunk.size} 回 答えを選んだ"
    when :visit
      (chunk.size > 1) ? "#{e.data[:text]}(#{chunk.size} 回)" : e.data[:text]
    else
      e.data[:text]
    end
  end

  def ref(event)
    s = event.data[:session]
    s ? "study_session:#{s.id}" : "path:#{event.data[:path]}"
  end

  # [1, 2, 3, 5] → "1〜3, 5"
  def ranges(numbers)
    numbers.uniq.sort.slice_when { |a, b| b != a + 1 }.map { (it.size > 1) ? "#{it.first}〜#{it.last}" : it.first.to_s }.join(", ")
  end
end
