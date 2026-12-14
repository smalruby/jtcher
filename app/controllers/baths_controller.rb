# 風呂の暗記カードを始める。今日の出番のカードを決めて StudySession(kind: bath)に残す。
class BathsController < ApplicationController
  def new
    @schedule = Cards::Schedule.new(Current.user)
    @cards_today = Cards::Today.new(Current.user)
  end

  def create
    deck = Cards::Schedule.new(Current.user).deck
    if deck.empty?
      redirect_to root_path, notice: "今日のカードはもうありません。また明日"
    else
      session = Current.user.study_sessions.create!(kind: "bath", card_keys: deck.map(&:key), started_at: Time.current)
      redirect_to study_session_path(session)
    end
  end
end
