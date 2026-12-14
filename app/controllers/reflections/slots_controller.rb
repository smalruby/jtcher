# 振り返りで押した枠の中身(Turbo Frame「slot_detail」): その枠の問題と、最後に解いた結果
class Reflections::SlotsController < ApplicationController
  def show
    @meter = PassMeter.new(Current.user)
    @estimate = @meter.slots.find { it.slot.number == params[:id].to_i } or raise ActiveRecord::RecordNotFound
    @questions = Question.active.where(source: "book").ordered.select { it.slot_numbers.include?(@estimate.slot.number) }
    @last = Attempt.joins(:study_session).merge(Current.user.study_sessions.counted)
      .where(question_id: @questions.map(&:id)).order(:answered_at, :id).group_by(&:question_id).transform_values(&:last)
  end
end
