# frozen_string_literal: true

class AccountsController < ApplicationController
  PAGE_SIZE     = 20
  PAGE_SIZE_MAX = 200

  include AccountControllerConcern
  include SignatureAuthentication
  include Redisable

  vary_by -> { actors_require_signature? ? 'Accept, Accept-Language, Cookie, Signature' : 'Accept, Accept-Language, Cookie' }

  before_action :require_account_signature!, if: -> { request.format == :json && actors_require_signature? }

  skip_around_action :set_locale, if: -> { [:json, :rss].include?(request.format&.to_sym) }
  skip_before_action :require_functional!, unless: :limited_federation_mode?

  content_security_policy only: :embed do |policy|
    policy.frame_ancestors(false)
  end

  def show
    respond_to do |format|
      format.html do
        expires_in(15.seconds, public: true, stale_while_revalidate: 30.seconds, stale_if_error: 1.hour) unless user_signed_in?

        redirect_to short_account_path(@account) if account_id_param.present? && username_param.blank?
      end

      format.rss do
        expires_in 1.minute, public: true

        limit     = params[:limit].present? ? [params[:limit].to_i, PAGE_SIZE_MAX].min : PAGE_SIZE
        @statuses = filtered_statuses.without_reblogs.limit(limit)
        @statuses = preload_collection(@statuses, Status)
      end

      format.json do
        expires_in 3.minutes, public: !(actors_require_signature? && signed_request_account.present?)

        record_reach!

        render_with_cache json: @account, content_type: 'application/activity+json', serializer: ActivityPub::ActorSerializer, adapter: ActivityPub::Adapter
      end
    end
  end

  def embed
    show_account = params.fetch(:show_account, 'true')
    num_posts = params.fetch(:num_posts, '5')

    raise ActionController::BadRequest unless %w(true false).include?(show_account)
    raise ActionController::BadRequest unless num_posts.is_a?(String) &&
      num_posts.match?(/\A\d{1,2}\z/) &&
      num_posts.to_i.positive? &&
      num_posts.to_i <= 20

    @embed_props = { show_account: show_account == 'true', num_posts: num_posts.to_i }

    expires_in 180, public: true
    response.headers.delete('X-Frame-Options')

    render layout: 'embedded'
  end

  private

  def record_reach!
    AccountReachFilter.record_reach_for(@account.id, signed_request_account&.preferred_inbox_url)
  end

  def filtered_statuses
    default_statuses.tap do |statuses|
      statuses.merge!(hashtag_scope)    if tag_requested?
      statuses.merge!(only_media_scope) if media_requested?
      statuses.merge!(no_replies_scope) unless replies_requested?
    end
  end

  def default_statuses
    @account.statuses.distributable_visibility
  end

  def only_media_scope
    Status.joins(:media_attachments).merge(@account.media_attachments).group(:id)
  end

  def no_replies_scope
    Status.without_replies
  end

  def hashtag_scope
    tag = Tag.find_normalized(params[:tag])

    if tag
      Status.tagged_with(tag.id)
    else
      Status.none
    end
  end

  def username_param
    params[:username]
  end

  def account_id_param
    params[:id]
  end

  def skip_temporary_suspension_response?
    request.format == :json
  end

  def rss_url
    if tag_requested?
      short_account_tag_url(@account, params[:tag], format: 'rss')
    else
      short_account_url(@account, format: 'rss')
    end
  end
  helper_method :rss_url

  def media_requested?
    path_without_format.end_with?('/media') && !tag_requested?
  end

  def replies_requested?
    path_without_format.end_with?('/with_replies') && !tag_requested?
  end

  def tag_requested?
    path_without_format.end_with?(Addressable::URI.parse("/tagged/#{params[:tag]}").normalize)
  end

  def path_without_format
    request.path.split('.').first
  end
end
