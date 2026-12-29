# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resource :me, only: [:show, :update], controller: "accounts" do
    resources :teams, only: [:index], module: :accounts
  end
  resources :skills, only: [:index]
  resources :teams, only: [:index, :show, :create, :update, :destroy] do
    resources :memberships, only: [:create, :destroy], module: :teams do
      resource :approval, only: [:create], module: :memberships
    end
  end
  resources :events, only: [:index, :show, :create, :update, :destroy], param: :slug do
    resources :teams, only: [:index, :show, :create, :update, :destroy], param: :slug, module: :events do
      resources :memberships, only: [:create, :destroy], module: :teams do
        resource :approval, only: [:create], module: :memberships
      end
    end
  end
  namespace :itch_io do
    resource :jam, only: [:show]
  end
  resources :groups, only: [:update], param: :name
  resources :companies, only: [:create]

  namespace :admin do
    resources :accounts, only: [:index, :show, :destroy]
    resources :teams, only: [:index, :show, :destroy] do
      resources :memberships, only: [:destroy], module: :teams
    end
    resources :companies, only: [:index, :destroy]
    resources :groups, only: [:index]
  end

  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
end
