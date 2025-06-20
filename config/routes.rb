Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  namespace :api do
    namespace :v1 do
      post 'login', to: 'authentication#login'
      resources :users, param: :_username
      resources :appointments, only: [:create, :index, :destroy, :update]
      resources :doctor_availabilities, only: [:create, :index]
<<<<<<< Updated upstream
      get 'ai/tablet_info', to: 'ai#tablet_info'


    get 'appointments/available_slots', to: 'appointments#available_slots'
=======
<<<<<<< Updated upstream
>>>>>>> Stashed changes
      resources :blogs
=======
      get 'ai/tablet_info', to: 'ai#tablet_info'


      get 'appointments/available_slots', to: 'appointments#available_slots'
      resources :blogs, only: [:create, :index, :destroy, :update, :show]
>>>>>>> Stashed changes
    end
  end
end
