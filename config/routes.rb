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
  # 風呂の暗記カード: 始める(create)と、1 枚ずつ押す(study_sessions/:id の card_reviews)
  resource :bath, only: %i[new create]
  resources :study_sessions, only: :show do
    resources :card_reviews, only: :create do  # 覚えた・まだ(Turbo Stream で返す)
      resource :cancellation, only: :create, module: :card_reviews  # 押し間違いを取り消す
    end
    resource :current_question, only: :show   # Turbo Frame「question」の中身
    resources :attempts, only: :create        # 答える(Turbo Stream で返す)
    resource :end, only: :create, controller: "study_session_ends"
  end
  resources :questions, only: :show

  get "up" => "rails/health#show", :as => :rails_health_check
  # ホーム画面に置くための manifest(アイコン・色)。service worker は使わない
  get "manifest" => "rails/pwa#manifest", :as => :pwa_manifest
end
