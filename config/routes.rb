Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", :as => :rails_health_check

  resources :questions, only: [:index, :show]

  # A practice test lives in the session; answering it is the only write in the app.
  resource :mock_test, only: [:new, :create, :show, :update]
  get "mock_test/result", to: "mock_tests#result", as: :mock_test_result

  root "questions#home"
end
