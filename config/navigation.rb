# frozen_string_literal: true

SimpleNavigation::Configuration.run do |navigation|
  self_destruct = SelfDestructHelper.self_destruct?

  navigation.items do |n|
    n.item :web, navigation_label('chevron_left', t('settings.back')), root_path

    n.item :software_updates,
           SoftwareUpdate.urgent_pending? ? navigation_label('report', t('admin.critical_update_pending')) : navigation_label('system_update_alt', t('admin.update_available')),
           admin_software_updates_path,
           html: { class: SoftwareUpdate.urgent_pending? || SoftwareDeprecation.current&.unsupported? ? 'warning' : nil },
           if: -> { Rails.configuration.x.mastodon.software_update_url.present? && current_user.can?(:view_devops) && SoftwareUpdate.pending? }

    n.item :profile, navigation_label('person', t('settings.profile')), settings_profile_path, if: -> { current_user.functional? && !self_destruct }, highlights_on: %r{/settings/profile|/settings/featured_tags|/settings/verification}
    n.item :privacy, navigation_label('globe', t('privacy.title')), settings_privacy_path, if: -> { current_user.functional? && !self_destruct }, highlights_on: %r{/settings/privacy|/settings/relay_preferences}

    n.item :preferences, navigation_label('settings', t('settings.preferences')), settings_preferences_path, if: -> { current_user.functional? && !self_destruct } do |s|
      s.item :appearance, navigation_label('computer', t('settings.appearance')), settings_preferences_appearance_path
      s.item :posting_defaults, navigation_label('edit_square', t('preferences.posting_defaults')), settings_preferences_posting_defaults_path
      s.item :notifications, navigation_label('mail', t('settings.notifications')), settings_preferences_notifications_path
      s.item :other, navigation_label('tune', t('preferences.other')), settings_preferences_other_path
    end

    n.item :relationships, navigation_label('groups', t('settings.relationships')), relationships_path, if: -> { current_user.functional? && !self_destruct } do |s|
      s.item :current, navigation_label('groups', t('settings.relationships')), relationships_path
      s.item :severed_relationships, navigation_label('link_off', t('settings.severed_relationships')), severed_relationships_path
    end

    n.item :filters, navigation_label('filter_alt', t('filters.index.title')), filters_path, highlights_on: %r{/filters}, if: -> { current_user.functional? && !self_destruct }
    n.item :statuses_cleanup, navigation_label('history', t('settings.statuses_cleanup')), statuses_cleanup_path, if: -> { current_user.functional_or_moved? && !self_destruct }

    n.item :security, navigation_label('account_circle', t('settings.account')), edit_user_registration_path do |s|
      s.item :password, navigation_label('lock', t('settings.account_settings')), edit_user_registration_path, highlights_on: %r{^/auth|/settings/delete|/settings/migration|/settings/aliases|/settings/login_activities|^/disputes}
      s.item :two_factor_authentication, navigation_label('safety_check', t('settings.two_factor_authentication')), settings_two_factor_authentication_methods_path, highlights_on: %r{/settings/two_factor_authentication|/settings/otp_authentication|/settings/security_keys}
      s.item :authorized_apps, navigation_label('list_alt', t('settings.authorized_apps')), oauth_authorized_applications_path, if: -> { !self_destruct }
    end

    n.item :data, navigation_label('cloud_sync', t('settings.import_and_export')), settings_export_path do |s|
      s.item :import, navigation_label('cloud_upload', t('settings.import')), settings_imports_path, highlights_on: %r{/settings/imports}, if: -> { current_user.functional? && !self_destruct }
      s.item :export, navigation_label('cloud_download', t('settings.export')), settings_export_path
    end

    n.item :user_invites, navigation_label('person_add', t('invites.title')), invites_path, if: -> { current_user.can?(:invite_users) && current_user.functional? && !self_destruct }
    n.item :development, navigation_label('code', t('settings.development')), settings_applications_path, highlights_on: %r{/settings/applications}, if: -> { current_user.functional? && !self_destruct }

    n.item :trends, navigation_label('trending_up', t('admin.trends.title')), admin_trends_statuses_path, if: -> { current_user.can?(:manage_taxonomies) && !self_destruct } do |s|
      s.item :statuses, navigation_label('chat_bubble', t('admin.trends.statuses.title')), admin_trends_statuses_path, highlights_on: %r{/admin/trends/statuses}
      s.item :tags, navigation_label('tag', t('admin.trends.tags.title')), admin_trends_tags_path, highlights_on: %r{/admin/trends/tags}
      s.item :links, navigation_label('breaking_news', t('admin.trends.links.title')), admin_trends_links_path, highlights_on: %r{/admin/trends/links}
      s.item :follow_recommendations, navigation_label('person_add', t('admin.follow_recommendations.title')), admin_follow_recommendations_path, highlights_on: %r{/admin/follow_recommendations}
    end

    n.item :moderation, navigation_label('gavel', t('moderation.title')), nil, if: -> { current_user.can?(:manage_reports, :view_audit_log, :manage_users, :manage_invites, :manage_taxonomies, :manage_federation, :manage_blocks) && !self_destruct } do |s|
      s.item :reports, navigation_label('flag', t('admin.reports.title')), admin_reports_path, highlights_on: %r{/admin/reports|admin/report_notes}, if: -> { current_user.can?(:manage_reports) }
      s.item :appeals, navigation_label('feedback', t('admin.disputes.appeals.title')), admin_disputes_appeals_path, highlights_on: %r{/admin/disputes/}, if: -> { current_user.can?(:manage_appeals) }
      s.item :accounts, navigation_label('groups', t('admin.accounts.title')), admin_accounts_path(origin: 'local'), highlights_on: %r{/admin/accounts|admin/account_moderation_notes|/admin/pending_accounts|/admin/users}, if: -> { current_user.can?(:manage_users) }
      s.item :tags, navigation_label('tag', t('admin.tags.title')), admin_tags_path, highlights_on: %r{/admin/tags}, if: -> { current_user.can?(:manage_taxonomies) }
      s.item :invites, navigation_label('person_add', t('admin.invites.title')), admin_invites_path, if: -> { current_user.can?(:manage_invites) }
      s.item :instances, navigation_label('cloud', t('admin.instances.title')), admin_instances_path(limited: limited_federation_mode? ? nil : '1'), highlights_on: %r{/admin/instances|/admin/domain_blocks|/admin/domain_allows|/admin/export_domain_blocks}, if: lambda {
        current_user.can?(:manage_federation)
      }
      s.item :moderation_subscriptions, navigation_label('cloud_download', t('admin.moderation_subscriptions.title')), admin_moderation_suggestions_path, highlights_on: %r{/admin/moderation_subscriptions|/admin/moderation_suggestions}, if: -> { Mastodon::Feature.moderation_subscriptions_enabled? && current_user.can?(:manage_federation) }
      s.item :email_domain_blocks, navigation_label('mail', t('admin.email_domain_blocks.title')), admin_email_domain_blocks_path, highlights_on: %r{/admin/email_domain_blocks}, if: -> { current_user.can?(:manage_blocks) }
      s.item :username_blocks, navigation_label('supervised_user_circle_off', t('admin.username_blocks.title')), admin_username_blocks_path, highlights_on: %r{/admin/username_blocks}, if: -> { current_user.can?(:manage_blocks) }
      s.item :ip_blocks, navigation_label('hide_source', t('admin.ip_blocks.title')), admin_ip_blocks_path, highlights_on: %r{/admin/ip_blocks}, if: -> { current_user.can?(:manage_blocks) }
      s.item :warning_presets, navigation_label('quick_phrases', t('admin.warning_presets.navigation_title')), admin_warning_presets_path, highlights_on: %r{/admin/warning_presets}, if: -> { current_user.can?(:manage_settings) }
      s.item :action_logs, navigation_label('list', t('admin.action_logs.title')), admin_action_logs_path, if: -> { current_user.can?(:view_audit_log) }
    end

    n.item :admin, navigation_label('manufacturing', t('admin.title')), nil, if: -> { current_user.can?(:view_dashboard, :manage_settings, :manage_rules, :manage_announcements, :manage_custom_emojis, :manage_webhooks, :manage_federation) && !self_destruct } do |s|
      s.item :dashboard, navigation_label('speed', t('admin.dashboard.title')), admin_dashboard_path, if: -> { current_user.can?(:view_dashboard) }
      s.item :server_checks, navigation_label('ecg_heart', t('admin.server_checks.title')), admin_server_checks_path, if: -> { current_user.can?(:view_dashboard) }
      s.item :settings, navigation_label('tune', t('admin.settings.title')), admin_settings_path, if: -> { current_user.can?(:manage_settings) }, highlights_on: %r{/admin/settings}
      s.item :terms_of_service, navigation_label('description', t('admin.terms_of_service.title')), admin_terms_of_service_index_path, highlights_on: %r{/admin/terms_of_service}, if: -> { current_user.can?(:manage_rules) }
      s.item :rules, navigation_label('gavel', t('admin.rules.title')), admin_rules_path, highlights_on: %r{/admin/rules}, if: -> { current_user.can?(:manage_rules) }
      s.item :roles, navigation_label('contact_mail', t('admin.roles.title')), admin_roles_path, highlights_on: %r{/admin/roles}, if: -> { current_user.can?(:manage_roles) }
      s.item :announcements, navigation_label('campaign', t('admin.announcements.title')), admin_announcements_path, highlights_on: %r{/admin/announcements}, if: -> { current_user.can?(:manage_announcements) }
      s.item :email_subscriptions, navigation_label('mail', t('admin.email_subscriptions.index.title')), admin_email_subscriptions_path, highlights_on: %r{/admin/email_subscriptions}, if: -> { current_user.can?(:manage_settings) }
      s.item :custom_emojis, navigation_label('mood', t('admin.custom_emojis.title')), admin_custom_emojis_path, highlights_on: %r{/admin/custom_emojis}, if: -> { current_user.can?(:manage_custom_emojis) }
      s.item :webhooks, navigation_label('inbox', t('admin.webhooks.title')), admin_webhooks_path, highlights_on: %r{/admin/webhooks}, if: -> { current_user.can?(:manage_webhooks) }
      s.item :fasp, navigation_label('extension', t('admin.fasp.title')), admin_fasp_providers_path, highlights_on: %r{/admin/fasp}, if: -> { current_user.can?(:manage_federation) } if Mastodon::Feature.fasp_enabled?
      s.item :relays, navigation_label('captive_portal', t('admin.relays.title')), admin_relays_path, highlights_on: %r{/admin/relays}, if: -> { !limited_federation_mode? && current_user.can?(:manage_federation) }
    end

    n.item :sidekiq, navigation_label('diamond', 'Sidekiq'), sidekiq_path, link_html: { target: 'sidekiq' }, if: -> { current_user.can?(:view_devops) }
    n.item :pghero, navigation_label('database', 'PgHero'), pghero_path, link_html: { target: 'pghero' }, if: -> { current_user.can?(:view_devops) }
    n.item :logout, navigation_label('logout', t('auth.logout')), destroy_user_session_path, link_html: { 'data-method' => 'delete', 'data-confirm' => t('admin.accounts.are_you_sure') }
  end
end
