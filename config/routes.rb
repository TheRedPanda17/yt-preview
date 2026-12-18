Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Root
  root "pages#home"

  # Admin authentication
  namespace :admin do
    get "signup", to: "registrations#new"
    post "signup", to: "registrations#create"
    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy"

    get "account", to: "account#edit"
    patch "account", to: "account#update"

    resources :recipients, only: [ :index, :create, :update, :destroy ]
    resources :channel_videos do
      collection do
        post :import
      end
    end

    resources :videos do
      member do
        patch :end_voting
        patch :reopen_voting
        patch :start_new_round
        patch :begin_concept_planning
        patch :advance_to_voting
        patch :update_ab_results
        get :preview_voting
        get :concept_results
        get :voting_results
        get :compose
        get :channel_preview
        get "channel_preview/:pair_id", to: "videos#channel_preview_pair", as: :channel_preview_pair
        post :create_pair
        post :create_concept_pair
        post :create_variant_inline
        post :create_concept_inline
      end
      resources :video_shares, only: [ :create, :destroy ], path: "shares" do
        member do
          delete :clear_votes
        end
      end
      resources :concepts do
        member do
          patch :move
          patch :pick
        end
        resources :concept_pairs, path: "pairs" do
          member do
            patch :move
          end
        end
      end
      resources :variants do
        member do
          patch :move
          patch :restore
        end
        resources :pairs, controller: "pairs" do
          member do
            patch :move
            patch :restore
          end
        end
      end
    end
  end

  # Public preview & voting (recipient token required)
  get "p/:share_token/r/:recipient_token", to: "previews#show", as: :preview
  post "p/:share_token/r/:recipient_token/vote_concept", to: "votes#vote_concept", as: :vote_concept
  post "p/:share_token/r/:recipient_token/vote_variant", to: "votes#vote_variant", as: :vote_variant
  post "p/:share_token/r/:recipient_token/vote_pair", to: "votes#vote_pair", as: :vote_pair
  post "p/:share_token/r/:recipient_token/top_picks", to: "votes#vote_top_picks", as: :vote_top_picks
  post "p/:share_token/r/:recipient_token/feedback", to: "votes#submit_feedback", as: :submit_feedback

  # Voter profile
  get "profile", to: "profiles#show", as: :profile

  # Catch requests without recipient token
  get "p/:share_token", to: "previews#unauthorized", as: :preview_unauthorized
end
