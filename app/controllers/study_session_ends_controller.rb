# 勉強のまとまりを終える(終わりの出来事を足す)。
# 終えたことと、その回でもらったポイントを、今日の画面の上にトーストで出す(flash[:toast]。docs/adr/0013 の要望 3)
class StudySessionEndsController < ApplicationController
  def create
    study_session = Current.user.study_sessions.find(params[:study_session_id])
    study_session.create_end_record!(ended_at: Time.current) unless study_session.ended?
    flash[:toast] = summary(study_session)
    # 今日の画面で、やり終えたカードに 1 回だけ「済み」の演出をする(docs/adr/0016)
    flash[:done] = study_session.kind
    redirect_to root_path
  end

  private

  def summary(s)
    detail = if s.cards?
      "#{s.card_reviews.effective.distinct.count(:card_id)} 枚めくって、覚えた #{s.remembered_cards} 枚"
    elsif s.attempts.any?
      "#{s.attempts.size} 問中 #{s.correct_count} 問正解"
    end
    # 1 行目: 何を終えたか。2 行目: 中身ともらったポイント
    ["#{s.kind_label}を終えました", [detail, "+#{Points.for_session(s)} pt"].compact.join("・")]
  end
end
