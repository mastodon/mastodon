# frozen_string_literal: true

namespace :api, format: false do
  namespace :fasp do
    namespace :debug do
      namespace :v0 do
        namespace :callback do
          resources :responses, only: [:create]
        end
      end
    end

    namespace :data_sharing do
      namespace :v0 do
        resources :backfill_requests, only: [:create] do
          resource :continuation, only: [:create]
        end

        resources :event_subscriptions, only: [:create, :destroy]
      end
    end

    namespace :rms do
      namespace :v0 do
        namespace :hooks do
          resource :create, only: [:create]
        end
      end
    end

    namespace :registration do
      resource :completion, only: [:show]
    end

    # Declare empty root route to get a helper method for the
    # FASP base URL
    root ''
  end
end

namespace :admin do
  namespace :fasp do
    namespace :debug do
      resources :callbacks, only: [:index, :destroy]
    end

    resources :providers do
      resources :debug_calls, only: [:create]

      resource :registration, only: [:new, :create, :destroy]
    end

    resources :capabilities, only: [] do
      resource :activation, only: [:create, :destroy], controller: 'capability_activations'
    end
  end
end
