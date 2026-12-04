# frozen_string_literal: true

class Admin::ActionLogFilter
  KEYS = %i(
    action_type
    account_id
    target_type
    target_account_id
    target_domain
    target_tag
  ).freeze

  INSTANCE_TARGET_TYPES = %w(
    DomainBlock
    DomainAllow
    Instance
    UnavailableDomain
  ).freeze

  ACTION_TYPE_MAP = {
    approve_appeal: { target_type: 'Appeal', action: 'approve' }.freeze,
    approve_user: { target_type: 'User', action: 'approve' }.freeze,
    assigned_to_self_report: { target_type: 'Report', action: 'assigned_to_self' }.freeze,
    change_email_user: { target_type: 'User', action: 'change_email' }.freeze,
    change_role_user: { target_type: 'User', action: 'change_role' }.freeze,
    confirm_user: { target_type: 'User', action: 'confirm' }.freeze,
    create_account_warning: { target_type: 'AccountWarning', action: 'create' }.freeze,
    create_announcement: { target_type: 'Announcement', action: 'create' }.freeze,
    create_canonical_email_block: { target_type: 'CanonicalEmailBlock', action: 'create' }.freeze,
    create_custom_emoji: { target_type: 'CustomEmoji', action: 'create' }.freeze,
    create_domain_allow: { target_type: 'DomainAllow', action: 'create' }.freeze,
    create_domain_block: { target_type: 'DomainBlock', action: 'create' }.freeze,
    create_email_domain_block: { target_type: 'EmailDomainBlock', action: 'create' }.freeze,
    create_ip_block: { target_type: 'IpBlock', action: 'create' }.freeze,
    create_moderation_subscription: { target_type: 'ModerationSubscription', action: 'create' }.freeze,
    create_relay: { target_type: 'Relay', action: 'create' }.freeze,
    create_unavailable_domain: { target_type: 'UnavailableDomain', action: 'create' }.freeze,
    create_user_role: { target_type: 'UserRole', action: 'create' }.freeze,
    create_username_block: { target_type: 'UsernameBlock', action: 'create' }.freeze,
    demote_user: { target_type: 'User', action: 'demote' }.freeze,
    destroy_account: { target_type: 'Account', action: 'destroy' }.freeze,
    destroy_announcement: { target_type: 'Announcement', action: 'destroy' }.freeze,
    destroy_canonical_email_block: { target_type: 'CanonicalEmailBlock', action: 'destroy' }.freeze,
    destroy_collection: { target_type: 'Collection', action: 'destroy' }.freeze,
    destroy_custom_emoji: { target_type: 'CustomEmoji', action: 'destroy' }.freeze,
    destroy_domain_allow: { target_type: 'DomainAllow', action: 'destroy' }.freeze,
    destroy_domain_block: { target_type: 'DomainBlock', action: 'destroy' }.freeze,
    destroy_email_domain_block: { target_type: 'EmailDomainBlock', action: 'destroy' }.freeze,
    destroy_instance: { target_type: 'Instance', action: 'destroy' }.freeze,
    destroy_ip_block: { target_type: 'IpBlock', action: 'destroy' }.freeze,
    destroy_moderation_subscription: { target_type: 'ModerationSubscription', action: 'destroy' }.freeze,
    destroy_relay: { target_type: 'Relay', action: 'destroy' }.freeze,
    destroy_status: { target_type: 'Status', action: 'destroy' }.freeze,
    destroy_unavailable_domain: { target_type: 'UnavailableDomain', action: 'destroy' }.freeze,
    destroy_user_role: { target_type: 'UserRole', action: 'destroy' }.freeze,
    destroy_username_block: { target_type: 'UsernameBlock', action: 'destroy' }.freeze,
    disable_2fa_user: { target_type: 'User', action: 'disable_2fa' }.freeze,
    disable_custom_emoji: { target_type: 'CustomEmoji', action: 'disable' }.freeze,
    disable_relay: { target_type: 'Relay', action: 'disable' }.freeze,
    disable_sign_in_token_user: { target_type: 'User', action: 'disable_sign_in_token' }.freeze,
    disable_user: { target_type: 'User', action: 'disable' }.freeze,
    enable_custom_emoji: { target_type: 'CustomEmoji', action: 'enable' }.freeze,
    enable_relay: { target_type: 'Relay', action: 'enable' }.freeze,
    enable_sign_in_token_user: { target_type: 'User', action: 'enable_sign_in_token' }.freeze,
    enable_user: { target_type: 'User', action: 'enable' }.freeze,
    memorialize_account: { target_type: 'Account', action: 'memorialize' }.freeze,
    promote_user: { target_type: 'User', action: 'promote' }.freeze,
    publish_terms_of_service: { target_type: 'TermsOfService', action: 'publish' }.freeze,
    reject_appeal: { target_type: 'Appeal', action: 'reject' }.freeze,
    reject_user: { target_type: 'User', action: 'reject' }.freeze,
    remove_avatar_user: { target_type: 'User', action: 'remove_avatar' }.freeze,
    remove_header_user: { target_type: 'User', action: 'remove_header' }.freeze,
    reopen_report: { target_type: 'Report', action: 'reopen' }.freeze,
    resend_user: { target_type: 'User', action: 'resend' }.freeze,
    reset_password_user: { target_type: 'User', action: 'reset_password' }.freeze,
    resolve_report: { target_type: 'Report', action: 'resolve' }.freeze,
    sensitive_account: { target_type: 'Account', action: 'sensitive' }.freeze,
    silence_account: { target_type: 'Account', action: 'silence' }.freeze,
    suspend_account: { target_type: 'Account', action: 'suspend' }.freeze,
    unassigned_report: { target_type: 'Report', action: 'unassigned' }.freeze,
    unblock_email_account: { target_type: 'Account', action: 'unblock_email' }.freeze,
    unsensitive_account: { target_type: 'Account', action: 'unsensitive' }.freeze,
    unsilence_account: { target_type: 'Account', action: 'unsilence' }.freeze,
    unsuspend_account: { target_type: 'Account', action: 'unsuspend' }.freeze,
    update_announcement: { target_type: 'Announcement', action: 'update' }.freeze,
    update_collection: { target_type: 'Collection', action: 'update' }.freeze,
    update_custom_emoji: { target_type: 'CustomEmoji', action: 'update' }.freeze,
    update_domain_block: { target_type: 'DomainBlock', action: 'update' }.freeze,
    update_ip_block: { target_type: 'IpBlock', action: 'update' }.freeze,
    update_moderation_subscription: { target_type: 'ModerationSubscription', action: 'update' }.freeze,
    update_report: { target_type: 'Report', action: 'update' }.freeze,
    update_status: { target_type: 'Status', action: 'update' }.freeze,
    update_tag: { target_type: 'Tag', action: 'update' }.freeze,
    update_user_role: { target_type: 'UserRole', action: 'update' }.freeze,
    update_username_block: { target_type: 'UsernameBlock', action: 'update' }.freeze,
  }.freeze

  IGNORED_PARAMS = %w(page).freeze

  attr_reader :params

  def self.target_types
    ACTION_TYPE_MAP
      .values
      .pluck(:target_type)
      .uniq
      .map { |type| [type.constantize.model_name.human(default: type.titleize), type] }
  end

  def self.action_types(target_type)
    ACTION_TYPE_MAP
      .filter_map { |key, value| [I18n.t("admin.action_logs.action_types.#{key}"), key] if value[:target_type] == target_type }
  end

  def initialize(params)
    @params = params.to_h.with_indifferent_access
  end

  def results
    scope = latest_action_logs.includes(:target, :account)

    relevant_params.each do |key, value|
      next if IGNORED_PARAMS.include?(key.to_s)

      scope.merge!(scope_for(key.to_s, value.to_s.strip)) if value.present?
    end

    scope
  end

  private

  def relevant_params
    params.tap do |args|
      args.delete(:action_type) if action_type_target_mismatch?
    end
  end

  def action_type_target_mismatch?
    action_type = ACTION_TYPE_MAP[params[:action_type]&.to_sym]

    params.key?(:target_type) &&
      action_type &&
      action_type[:target_type] != params[:target_type]
  end

  def scope_for(key, value)
    case key
    when 'action_type'
      latest_action_logs.where(ACTION_TYPE_MAP[value.to_sym])
    when 'account_id'
      latest_action_logs.where(account_id: value)
    when 'target_type'
      latest_action_logs.where(target_type: value)
    when 'target_account_id'
      account = Account.find_or_initialize_by(id: value)
      latest_action_logs.where(target: [account, account.user].compact)
    when 'target_domain'
      normalized_domain = TagManager.instance.normalize_domain(value)
      latest_action_logs.where(human_identifier: normalized_domain, target_type: INSTANCE_TARGET_TYPES)
    when 'target_tag'
      latest_action_logs.where(human_identifier: value)
    else
      raise Mastodon::InvalidParameterError, "Unknown filter: #{key}"
    end
  end

  def latest_action_logs
    Admin::ActionLog.latest
  end
end
