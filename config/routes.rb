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
  resources :events, only: [:index, :show, :create, :update, :destroy] do
    collection do
      resource :itch_jam, only: [:show], module: :events
    end
    resources :teams, only: [:index, :create], module: :events
  end
  resources :groups, only: [:update], param: :name
  resources :companies, only: [:create]

  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
end
