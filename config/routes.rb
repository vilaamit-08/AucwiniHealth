Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  namespace :api do
    namespace :v1 do
      post 'login', to: 'authentication#login'
      resources :users, param: :_username
      resources :appointments, only: [:create, :index, :show, :destroy, :update]
    end
  end
end
