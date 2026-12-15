# 模試・診断を始める。問題は始めるときに決めて StudySession に残す。
class ExamsController < ApplicationController
  def new
    @running = Current.user.study_sessions.where(kind: Exam::KINDS.keys).where.missing(:end_record).recent.first
    @past = Current.user.study_sessions.where(kind: Exam::KINDS.keys).includes(:attempts, :end_record).recent.limit(6)
  end

  def create
    kind = params[:kind]
    return redirect_to(new_exam_path, alert: "種類がちがいます") unless Exam.kind?(kind)

    config = Exam::KINDS.fetch(kind)
    extra = config[:weak_extra] ? PassMeter.new(Current.user).weakest(config[:weak_slots]).to_h { [it.slot.number, config[:weak_extra]] } : {}
    picker = Exam::Picker.new(Current.user)
    questions = config[:per_chapter] ? picker.pick_per_chapter(config[:per_chapter]) : picker.pick(per_slot: config[:per_slot], extra:)
    return redirect_to(new_exam_path, alert: "問題がありません(教材パックを取り込んでください)") if questions.empty?

    session = Current.user.study_sessions.create!(kind:, question_keys: questions.map(&:key), time_limit_minutes: config[:minutes], started_at: Time.current)
    redirect_to study_session_path(session)
  end
end
