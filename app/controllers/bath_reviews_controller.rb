# 今日の暗記カードを見返す。「覚えたカードはとばす」が既定。出番(Cards::Schedule)には数えない
class BathReviewsController < ApplicationController
  def create
    deck = Cards::Today.new(Current.user).deck(skip_remembered: params[:skip_remembered] != "0")
    if deck.empty?
      redirect_to root_path, notice: "見返すカードはありません(今日のカードは全部「覚えた」です)"
    else
      session = Current.user.study_sessions.create!(kind: "bath_review", card_keys: deck.map(&:key), started_at: Time.current)
      redirect_to study_session_path(session)
    end
  end
end
