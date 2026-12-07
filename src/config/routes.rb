Rails.application.routes.draw do
  root 'workshop#show'
  post 'workshop', to: 'workshop#update', as: :workshop

  resources :crafts, only: [:index, :show, :create, :destroy]
  get 'history', to: 'titles#show', as: :history
  get 'compare', to: 'comparisons#show', as: :compare

  get 'about', to: 'pages#about', as: :about
  get 'contact', to: 'pages#contact', as: :contact
end
