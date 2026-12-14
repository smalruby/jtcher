# 暗記カードの「覚えた」「まだ」。Turbo Streams で、カードの枠(card)・残りの枚数(bath_status)・取り消しのボタン(bath_undo)を書き換える。
class CardReviewsController < ApplicationController
  include LevelUp

  def create
    @study_session = Current.user.study_sessions.find(params[:study_session_id])
    card = @study_session.cards.find { it.id == params[:card_id].to_i } or raise ActiveRecord::RecordNotFound
    with_level_up { CardReview.record!(study_session: @study_session, card:, result: params[:result]) }

    respond_to do |format|
      format.turbo_stream { render "card_reviews/update" }
      format.html { redirect_to study_session_path(@study_session) }
    end
  end
end
