# frozen_string_literal: true

class Admin::ModerationSubscriptionsController < Admin::BaseController
  before_action :check_feature_enabled
  before_action :set_moderation_subscriptions, only: :index
  before_action :set_moderation_subscription, only: [:show, :edit, :update, :destroy]
  before_action :set_subscribed_advisories, only: :show

  def index
    authorize :moderation_subscription, :index?
  end

  def show
    authorize @moderation_subscription, :show?
  end

  def new
    authorize :moderation_subscription, :create?
    @moderation_subscription = ModerationSubscription.new

    render :preflight
  end

  def edit
    authorize @moderation_subscription, :update?
  end

  def create
    authorize :moderation_subscription, :create?

    if resource_params['type'].blank?
      @moderation_subscription = ModerationSubscription.new(resource_params)
      autofill_from_request!
      return render :new
    end

    # TODO: require confirmation for dangerous subscriptions

    @moderation_subscription = ModerationSubscription.new(resource_params.merge('type' => 'csv_list'))

    if @moderation_subscription.save
      log_action :create, @moderation_subscription
      redirect_to admin_moderation_subscriptions_path
    else
      render :new
    end
  end

  def update
    authorize @moderation_subscription, :update?

    # TODO: require confirmation for dangerous subscriptions

    if @moderation_subscription.update(resource_params)
      log_action :update, @moderation_subscription
      redirect_to admin_moderation_subscription_path(@moderation_subscription)
    else
      render :edit
    end
  end

  def destroy
    authorize @moderation_subscription, :destroy?

    ModerationSubscription.transaction do
      # Re-run moderation list service with empty list to ensure
      # Retractions are handled properly
      @moderation_subscription.advisories.delete_all
      ProcessModerationListsService.new.call

      @moderation_subscription.destroy!
      log_action :destroy, @moderation_subscription
    end

    redirect_to admin_moderation_subscriptions_path, notice: I18n.t('admin.moderation_subscriptions.destroyed_msg')
  end

  def logs
    authorize :moderation_subscription, :index?

    @action_logs = Admin::ActionLog.latest.where.not(moderation_subscription_id: nil).page(params[:page])
  end

  private

  def autofill_from_request!
    @moderation_subscription.type = @moderation_subscription.url.ends_with?('.csv') ? 'csv_list' : 'json'

    Request.new(:get, resource_params['url']).add_headers('Accept' => 'application/ld+json, application/json, text/csv').perform do |response|
      raise Mastodon::UnexpectedResponseError, response unless (200...300).cover?(response.code)

      case response.mime_type
      when 'text/csv'
        @moderation_subscription.type = 'csv_list'
      when 'application/json', 'application/ld+json', 'application/activity+json'
        @moderation_subscription.type = 'json'
        begin
          data = JSON.parse(response.body_with_limit)

          if data.is_a?(Array)
            @moderation_subscription.errors.add(:type, I18n.t('admin.moderation_subscriptions.errors.incompatible_json')) unless data.empty? || data.first['domain'].is_a?(String)
          # TODO: FIRES
          # elsif data.is_a?(Hash) && data['@context'].is_a?(Array) && data['@context'].include?('https://fires.fedimod.org/context/fires.jsonld')
          #   @moderation_subscription.type = 'fires'
          #   @moderation_subscription.name = data['name']
          else
            @moderation_subscription.errors.add(:type, I18n.t('admin.moderation_subscriptions.errors.incompatible_json'))
          end
        rescue JSON::ParserError
          @moderation_subscription.errors.add(:type, I18n.t('admin.moderation_subscriptions.errors.invalid_json'))
        end
      else
        @moderation_subscription.errors.add(:type, I18n.t('admin.moderation_subscriptions.errors.incompatible_format'))
      end
    end
  rescue Mastodon::UnexpectedResponseError, *Mastodon::HTTP_CONNECTION_ERRORS
    @moderation_subscription.errors.add(:type, I18n.t('admin.moderation_subscriptions.errors.unable_to_fetch'))
    @moderation_subscription.errors.add(:url, I18n.t('admin.moderation_subscriptions.errors.unable_to_fetch'))
  end

  def resource_params
    params.expect(
      moderation_subscription: [
        :name, :type, :url, :priority, :list_action, :apply_conditions, :retract_automatically
      ]
    )
  end

  def set_moderation_subscriptions
    @moderation_subscriptions = ModerationSubscription.order(priority: :asc)
  end

  def set_moderation_subscription
    @moderation_subscription = ModerationSubscription.find(params[:id])
  end

  def set_subscribed_advisories
    @subscribed_advisories = @moderation_subscription.advisories.order(id: :asc).page(params[:page])
  end

  def check_feature_enabled
    raise ActionController::RoutingError, 'Feature disabled' unless Mastodon::Feature.moderation_subscriptions_enabled?
  end
end
