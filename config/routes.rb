Rails.application.routes.draw do
  # Security: Block unused Active Storage direct uploads (audit A2, #235).
  post "/rails/active_storage/direct_uploads", to: ->(_env) { [ 404, {}, [] ] }

  devise_for :users, controllers: {
    registrations: "users/registrations",
    sessions: "users/sessions"
  }

  authenticated :user do
    root to: "workouts#new", as: :authenticated_root
  end

  unauthenticated do
    root to: "pages#home"
  end

  get "stage", to: "pages#stage"

  resources :shared_workouts, only: [ :index, :update ], path: "feed" do
    resource :like, only: [ :destroy, :create ]
  end

  resources :workout_sessions, only: [ :index, :show, :update ], path: "progress" do
    resource :shared_workout, only: [ :create ], path: "share"
  end

  resources :workouts, only: [ :new, :create, :show ], path: "train" do
    resources :workout_sessions, only: [ :create ]
    resources :workout_exercises, only: [ :show ]

    collection do
      get :generating
    end
  end

  scope :hevy, as: :hevy do
    post "connect", to: "hevy_connections#connect", as: :connect
    get "callback", to: "hevy_connections#callback", as: :callback
    delete "/", to: "hevy_connections#destroy", as: :disconnect
  end

  # Health check for uptime monitors: returns 200 if the app boots.
  get "up" => "rails/health#show", as: :rails_health_check
end
