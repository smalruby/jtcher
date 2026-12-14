# 朝の問題を始める。出す問題は始めるときに決めて StudySession に残す。
class MorningsController < ApplicationController
  def new
    @questions = Morning::Picker.new(Current.user).pick
  end

  def create
    questions = Morning::Picker.new(Current.user).pick
    if questions.empty?
      redirect_to root_path, alert: "解く問題がありません(教材パックを取り込んでください)"
    else
      session = Current.user.study_sessions.create!(kind: "morning", question_keys: questions.map(&:key), started_at: Time.current)
      redirect_to study_session_path(session)
    end
  end
end
