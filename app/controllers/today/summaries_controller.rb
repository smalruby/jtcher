# 今日の画面の数字(Turbo Frame「today_summary」の中身)
class Today::SummariesController < ApplicationController
  def show
    attempts = Attempt.joins(:study_session).where(study_sessions: {user_id: Current.user.id})
    @total = attempts.count
    @correct = attempts.where(correct: true).count
    @today = attempts.where(answered_at: Time.current.all_day).count
    @answered_by_chapter = attempts.joins(:question).group("questions.chapter_number").distinct.count(:question_id)
    @chapters = Chapter.ordered
    @questions_by_chapter = Question.active.where(source: "book").group(:chapter_number).count
    @reviews = Morning::Picker.new(Current.user).due_reviews.size
  end
end
