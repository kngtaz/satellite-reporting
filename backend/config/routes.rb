Rails.application.routes.draw do
  get "/healthz", to: proc { [200, {"Content-Type" => "application/json"}, ['{"status":"ok"}']] }

  namespace :api do
    namespace :v1 do
      post "session", to: "sessions#create"
      delete "session", to: "sessions#destroy"
      get "session", to: "sessions#show"

      resources :source_systems, only: [:index, :create, :show] do
        post "collect", to: "collections#create"
      end
      resources :collector_runs, only: [:index]
      resources :host_snapshots, only: [:index, :create]
      get "reports/summary", to: "reports#summary"
      post "consolidation/run", to: "consolidations#create"
    end
  end
end
