require "resque/server"
require "resque/scheduler"
require "resque/scheduler/server"

Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  resources :customers
  resources :loans do
    collection do
      get :by_email
    end
    member do
      patch :customer_accepts_loan
      patch :customer_rejects_loan
      patch :customer_pays_loan
    end
  end

  namespace :admin do
    resources :loans do
      patch :approve, on: :member
      patch :reject, on: :member
    end
  end
  get "customer_loans", to: "customers#customer_loans"
  get "loan_details", to: "loans#loan_details"
  # Defines the root path route ("/")
  root "loans#new"
  mount Resque::Server.new, at: "/resque"
end
