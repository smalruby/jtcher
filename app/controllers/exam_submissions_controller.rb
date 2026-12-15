# 模試・診断を提出する。最後に選んだ答えから Attempt を作り、終わりの出来事を足す。答えていない問題は記録しない(点では不正解)。
class ExamSubmissionsController < ApplicationController
  def create
    study_session = Current.user.study_sessions.find(params[:study_session_id])
    unless study_session.ended?
      StudySession.transaction do
        by_id = study_session.questions.index_by(&:id)
        study_session.latest_exam_answers.each do |question_id, answer|
          Attempt.answer!(study_session:, question: by_id.fetch(question_id), chosen: answer.chosen, confidence: answer.confidence)
        end
        study_session.create_end_record!(ended_at: Time.current)
      end
      PassEstimate.record!(Current.user)
    end
    redirect_to study_session_path(study_session)
  end
end
