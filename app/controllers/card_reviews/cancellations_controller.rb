# 押し間違いの取り消し。取り消したカードがもう一度出る(Turbo Streams で、はじめの 3 か所を書き換える)。
class CardReviews::CancellationsController < ApplicationController
  def create
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    review = @study_session.card_reviews.effective.find(params[:card_review_id])
    review.cancel!

    respond_to do |format|
      format.turbo_stream { render "card_reviews/update" }
      format.html { redirect_to study_session_path(@study_session) }
    end
  end
end
