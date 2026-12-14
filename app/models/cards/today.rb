module Cards
  # 今日押した暗記カード(風呂の暗記カードと見返し)。カードごとに今日最後に押した結果を見る。見返しのもとにする
  class Today
    def initialize(user, today: Date.current)
      @user = user
      @today = today
    end

    def latest
      @latest ||= CardReview.effective.joins(:study_session)
        .merge(@user.study_sessions.where(kind: %w[bath bath_review]))
        .where(reviewed_at: @today.all_day).includes(:card).order(:reviewed_at, :id)
        .group_by(&:card_id).transform_values(&:last)
    end

    def any? = latest.any?
    def forgot = latest.values.select { it.result == "forgot" }.map(&:card)
    def remembered = latest.values.select { it.result == "remembered" }.map(&:card)

    # 見返す順: 「まだ」を先に、「覚えた」は後回し(skip_remembered なら入れない)
    def deck(skip_remembered: true) = skip_remembered ? forgot : forgot + remembered
  end
end
