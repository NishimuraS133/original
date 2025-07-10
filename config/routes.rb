Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  
  get 'ramen/index' => 'ramen#index'

  get 'ramen/link'=> 'ramen#link'

  get 'ramen'=>'ramen#index'

  get 'tweets' => 'tweets#index'

  get 'tweets/new' => 'tweets#new'

  post 'tweets' => 'tweets#create'
  
  root 'ramen#index'

  get 'tweets/:id' => 'tweets#show',as: 'tweet'

  patch 'tweets/:id' => 'tweets#update'

  delete 'tweets/:id' => 'tweets#destroy'
    
  get 'tweets/:id/edit' => 'tweets#edit', as:'edit_tweet'
  # Defines the root path route ("/")
  # root "posts#index"
end
