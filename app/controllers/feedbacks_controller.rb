# AI への要望を書く。種類を変えると Turbo Frame「feedback_form」の中だけ入れ替わり、
# 送ると Turbo Streams で欄が空になって「これまでの要望」に 1 行増える。
class FeedbacksController < ApplicationController
  def new
    PageVisit.prune!
    @feedback = build_feedback(params[:category], question_key: params[:question])
    @feedbacks = Current.user.feedbacks.recent.limit(20)
    @opened_at = Time.current
    # 種類を変えたとき(枠の中の移動)は、枠の中身だけを返す
    render partial: "feedbacks/form_frame", locals: {feedback: @feedback, opened_at: @opened_at} if turbo_frame_request?
  end

  def create
    # 書く画面を開いた時刻(流れの行の番号を、開いたときと同じにする)
    opened_at = begin
      Time.zone.iso8601(params[:opened_at].to_s)
    rescue
      nil
    end
    opened_at = Time.current if opened_at.nil? || opened_at > Time.current || opened_at < 1.day.ago
    @feedback = Current.user.feedbacks.new(feedback_params)
    @feedback.version = Rails.configuration.x.version
    if @feedback.category == "trouble"
      picked = Array(params[:picked]).map(&:to_i)
      @feedback.timeline = Feedback::Timeline.new(Current.user, until_at: opened_at).lines.each_with_index.map { |l, i| l.merge("picked" => picked.include?(i)) }
    end
    if @feedback.save
      respond_to do |format|
        format.turbo_stream { @fresh = build_feedback(@feedback.category) }
        format.html { redirect_to new_feedback_path, notice: "残しました" }
      end
    else
      render turbo_stream: turbo_stream.replace("feedback_form", partial: "feedbacks/form_frame", locals: {feedback: @feedback, opened_at:}), status: :unprocessable_content
    end
  end

  private

  def build_feedback(category, question_key: nil)
    category = "trouble" unless Feedback::CATEGORIES.key?(category)
    question = Question.find_by(key: question_key) if question_key
    category = "content" if question
    Current.user.feedbacks.new(category:, question:)
  end

  def feedback_params
    category = params.dig(:feedback, :category)
    keys = Feedback::CATEGORIES.key?(category) ? Feedback.fields(category).map(&:first) : []
    attrs = params.expect(feedback: [:category, :reproducibility, :question_id, :screenshot, answers: keys])
    attrs[:reproducibility] = attrs[:reproducibility].presence
    attrs
  end
end
