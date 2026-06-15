Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :projects do
        resources :tasks
      end
      resources :tasks, only: [:index]
      post "register", to: "auth#register"
      post "login", to: "auth#login"
    end
  end
end
