Rails.application.routes.draw do
  resource :session
  resource :registration, only: [ :new, :create ]
  resources :passwords, param: :token

  resource :dashboard, only: [ :show ], controller: "dashboard"
  resources :categories
  resources :transactions
  resources :wallets
  resources :budgets
  resource :analytics, only: [ :show ], controller: "analytics"
  get "reports/export", to: "reports#export", as: :export_report

  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboard#show"
end
