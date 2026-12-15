# 振り返り: 20 の枠ごとの見込み(PassMeter)と弱いところ。PC は 1 画面に収める。
class ReflectionsController < ApplicationController
  def show
    @meter = PassMeter.new(Current.user)
    @mastery = Mastery.new(Current.user)
    @missed = Attempt.joins(:study_session).merge(Current.user.study_sessions.counted)
      .where(correct: false).includes(:question).order(answered_at: :desc).limit(40)
      .uniq(&:question_id).first(8)
  end
end
