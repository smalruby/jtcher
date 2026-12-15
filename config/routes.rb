Rails.application.routes.draw do
  resource :session
  resource :passkey_session, only: :create do
    post :options
  end
  resources :passkeys, only: %i[index create destroy] do
    collection do
      post :registration_options
      post :verify_password
      post :verify_options
      post :verify
    end
  end

  root "today#show"
  # 今日の画面の部品(Turbo Frames で遅れて読み込む)
  namespace :today do
    resource :summary, only: :show
  end

  # 朝の問題: 始める(new → create)と、1 問ずつ解く(study_sessions/:id)
  resource :morning, only: %i[new create]
  # 今日の復習: その日の朝の問題を解き直す(正解だった問題ははじめから正解)
  resource :review, only: :create
  # 模試・診断を始める(kind: mock / diagnostic)
  resource :exam, only: %i[new create]
  # 論述の練習を始める
  resource :essay, only: %i[new create]
  # 振り返り: 20 の枠の見込みと弱いところ。枠を押すと Turbo Frame「slot_detail」にその枠の問題
  resource :reflection, only: :show do
    resources :slots, only: :show, controller: "reflections/slots"
  end
  # ノート: 左に一覧、右の Turbo Frame「note」に中身
  resources :notes, only: %i[index show], param: :key
  # AI への要望: 種類ごとのテンプレートと、直近の流れ(docs/adr/0013)
  resources :feedbacks, only: %i[new create]
  # 設定: 出題の順番
  resource :course, only: :update
  # 風呂の暗記カード: 始める(create)と、1 枚ずつ押す(study_sessions/:id の card_reviews)
  resource :bath, only: %i[new create]
  # 今日の暗記カードを見返す(「まだ」のカードを何周も)
  resource :bath_review, only: :create
  resources :study_sessions, only: :show do
    resources :card_reviews, only: :create do  # 覚えた・まだ(Turbo Stream で返す)
      resource :cancellation, only: :create, module: :card_reviews  # 押し間違いを取り消す
    end
    resource :current_question, only: :show   # Turbo Frame「question」の中身
    resources :exam_answers, only: :create     # 模試・診断で選ぶ(Turbo Streams)
    resources :essay_drafts, only: :create     # 論述の答案を残す(Turbo Streams で「保存しました」)
    resource :submission, only: :create, controller: "exam_submissions"  # 模試・診断を提出する
    resources :questions, only: :show, param: :key, controller: "session_questions"  # 番号から開く(Turbo Frame「question」)
    resources :attempts, only: :create        # 答える(Turbo Stream で返す)
    resource :end, only: :create, controller: "study_session_ends"
  end
  resources :questions, only: :show

  get "up" => "rails/health#show", :as => :rails_health_check
  # ホーム画面に置くための manifest(アイコン・色)。service worker は使わない
  get "manifest" => "rails/pwa#manifest", :as => :pwa_manifest
end
