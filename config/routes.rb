Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", :as => :rails_health_check

  # Render the dynamic PWA files from app/views/pwa/ (the manifest is linked in the layout, the service worker is
  # registered in app/javascript/application.js).
  get "manifest" => "pwa#manifest", :as => :pwa_manifest
  get "service-worker" => "pwa#service_worker", :as => :pwa_service_worker

  resources :questions, only: [:index, :show]

  # A practice test lives in the session; answering it is the only write in the app.
  resource :mock_test, only: [:new, :create, :show, :update]
  get "mock_test/result", to: "mock_tests#result", as: :mock_test_result

  get "languages", to: "languages#index", as: :languages
  get "privacy", to: "pages#privacy", as: :privacy
  # The address published before the privacy page was renamed (store listings link to it).
  get "datenschutz", to: redirect("/privacy")

  root "questions#home"
end
