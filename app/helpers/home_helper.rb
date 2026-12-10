# frozen_string_literal: true

module HomeHelper
  def default_props
    {
      locale: I18n.locale,
    }
  end

  def account_link_url(account)
    if account.suspended?
      ActivityPub::TagManager.instance.url_for(account)
    else
      web_url("@#{account.pretty_acct}")
    end
  end

  def account_link_avatar_url(account)
    if current_account&.user&.setting_auto_play_gif
      account.avatar_original_url
    else
      account.avatar_static_url
    end
  end

  def field_verified_class(verified)
    if verified
      'verified'
    else
      'emojify'
    end
  end

  def sign_up_message
    if closed_registrations?
      t('auth.registration_closed', instance: site_hostname)
    elsif open_registrations?
      t('auth.register')
    elsif approved_registrations?
      t('auth.apply_for_account')
    end
  end
end
