# frozen_string_literal: true

namespace :admin do
  get '/dashboard', to: 'dashboard#index'

  resources :server_checks, only: [:index]
  get '/server_health', to: redirect('/admin/server_checks')
  post '/ignored_server_checks/:key', to: 'ignored_server_checks#create', as: 'ignored_server_check'
  delete '/ignored_server_checks/:key', to: 'ignored_server_checks#destroy'

  concern :batch do
    collection { post :batch }
  end

  resources :domain_allows, only: [:new, :create, :destroy]
  resources :domain_blocks, only: [:new, :create, :destroy, :update, :edit], concerns: :batch

  resources :export_domain_allows, only: [:new] do
    collection do
      get :export, constraints: { format: :csv }
      post :import
    end
  end

  resources :export_domain_blocks, only: [:new] do
    collection do
      get :export, constraints: { format: :csv }
      post :import
    end
  end

  resources :email_domain_blocks, only: [:index, :new, :create], concerns: :batch

  resources :email_subscriptions, only: [:index, :destroy] do
    collection do
      post :purge
      post :disable
    end
  end

  namespace :email_subscriptions do
    resource :setup, only: [:show, :create]
    resource :additional_footer_text, only: [:show, :update]

    resources :accounts, only: :show do
      member do
        post :enable
        post :disable
      end
    end
  end

  resources :action_logs, only: [:index]
  resources :warning_presets, except: [:new, :show]

  namespace :terms_of_service do
    resource :generate, only: [:show, :create]
    resource :history, only: [:show]
    resource :draft, only: [:show, :update]
  end

  resources :terms_of_service, only: [:index] do
    resource :preview, only: [:show], module: :terms_of_service
    resource :test, only: [:create], module: :terms_of_service
    resource :distribution, only: [:create], module: :terms_of_service
  end

  resources :announcements, except: [:show] do
    member do
      post :publish
      post :unpublish
    end

    resource :preview, only: [:show], module: :announcements
    resource :test, only: [:create], module: :announcements
    resource :distribution, only: [:create], module: :announcements
  end

  with_options to: redirect('/admin/settings/branding') do
    get '/settings'
    get '/settings/edit'
  end

  namespace :settings do
    resource :branding, only: [:show, :update], controller: 'branding'
    resource :registrations, only: [:show, :update], controller: 'registrations'
    resource :content_retention, only: [:show, :update], controller: 'content_retention'
    resource :about, only: [:show, :update], controller: 'about'
    resource :appearance, only: [:show, :update], controller: 'appearance'
    resource :discovery, only: [:show, :update], controller: 'discovery'
    resource :external, only: [:show, :update], controller: 'external'
    resource :crawlers, only: [:show, :update], controller: 'crawlers'
  end

  resources :site_uploads, only: [:destroy]

  resources :invites, only: [:index, :create, :destroy] do
    collection do
      post :deactivate_all
    end
  end

  resources :relays, only: [:index, :new, :create, :destroy] do
    member do
      post :enable
      post :disable
    end
  end

  resources :instances, only: [:index, :show, :destroy], constraints: { id: %r{[^/]+} }, format: 'html' do
    member do
      post :clear_delivery_errors
      post :restart_delivery
      post :stop_delivery
    end

    resources :moderation_notes, module: :instances, only: [:create, :destroy]
  end

  resources :moderation_subscriptions do
    collection do
      get :logs
    end
  end

  resources :moderation_suggestions do
    member do
      post :apply
    end
  end

  resources :rules, only: [:index, :new, :create, :edit, :update, :destroy] do
    member do
      post :move_up
      post :move_down
    end
  end

  resources :webhooks do
    member do
      post :enable
      post :disable
    end

    resource :secret, only: [], module: :webhooks do
      post :rotate
    end
  end

  resources :reports, only: [:index, :show] do
    # TODO: can be removed after 5.0.0
    resources :actions, only: [:create], module: :reports do
      collection do
        post :preview
      end
    end

    member do
      post :assign_to_self
      post :unassign
      post :reopen
      post :resolve
    end
  end

  resources :report_notes, only: [:create, :destroy]

  resources :accounts, only: [:index, :show, :destroy], concerns: :batch do
    scope module: :accounts do
      resource :header, only: :destroy
      resource :avatar, only: :destroy
      resource :email_blocks, only: :destroy
    end

    member do
      post :enable
      post :unsensitive
      post :unsilence
      post :unsuspend
      post :redownload
      post :memorialize
      post :approve
      post :reject
    end

    resource :moderation_action, only: [:new, :create], controller: 'accounts/moderation_actions' do
      collection do
        post :preview
      end
    end
    resource :change_email, only: [:show, :update]
    resource :reset, only: [:create]

    # TODO: can be removed after 5.0.0
    resource :action, only: [:new, :create], controller: 'accounts/moderation_actions'

    resources :collections, only: [:index, :show], concerns: :batch
    resources :statuses, only: [:index, :show], concerns: :batch

    resources :relationships, only: [:index]

    resource :confirmation, only: [:create] do
      collection do
        post :resend
      end
    end

    namespace :trends do
      resource :approval, only: [:create, :destroy]
    end

    namespace :follow_recommendations do
      resource :suppression, only: [:create, :destroy]
    end
  end

  resources :users, only: [] do
    scope module: :users do
      resource :two_factor_authentication, only: [:destroy]
      resource :sign_in_token_authentication, only: [:create, :destroy]
      resource :role, only: [:show, :update]
    end
  end

  resources :custom_emojis, only: [:index, :new, :create], concerns: :batch

  resources :ip_blocks, only: [:index, :new, :create], concerns: :batch

  resources :roles, except: [:show]
  resources :account_moderation_notes, only: [:create, :destroy]
  resource :follow_recommendations, only: [:show, :update]
  resources :tags, only: [:index, :show, :update]

  namespace :trends do
    with_options only: [:index], concerns: :batch do
      resources :links
      resources :tags
      resources :statuses
    end

    namespace :links do
      resources :preview_card_providers, only: [:index], path: :publishers, concerns: :batch
    end
  end

  namespace :disputes do
    resources :strikes, only: [:show, :index]

    resources :appeals, only: [:index] do
      member do
        post :approve
        post :reject
      end
    end
  end

  resources :software_updates, only: [:index]

  resources :username_blocks, except: [:show, :destroy], concerns: :batch
end
