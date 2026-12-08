# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Devise OmniAuth CAS configuration', type: :feature do
  subject(:options) { Devise.omniauth_configs[:cas].options }

  include_context 'with omniauth configuration'

  before do
    allow(Rails.configuration.x.omniauth).to receive_messages(cas_enabled?: true, saml_enabled?: false, oidc_enabled?: false)
  end

  context 'when CAS_DISPLAY_NAME is set' do
    let(:environment) { { CAS_DISPLAY_NAME: 'Example CAS' } }

    it_behaves_like 'an omniauth option', :display_name, 'Example CAS'
  end

  context 'when CAS_URL is set' do
    let(:environment) { { CAS_URL: 'https://cas.example' } }

    it_behaves_like 'an omniauth option', :url, 'https://cas.example'
  end

  context 'when CAS_HOST is set' do
    let(:environment) { { CAS_HOST: 'cas.example' } }

    it_behaves_like 'an omniauth option', :host, 'cas.example'
  end

  context 'when CAS_PORT is set' do
    let(:environment) { { CAS_PORT: '8443' } }

    it_behaves_like 'an omniauth option', :port, '8443'
  end

  context 'when CAS_SSL is set' do
    let(:environment) { { CAS_SSL: value } }

    it_behaves_like 'a boolean omniauth option', :ssl
  end

  context 'when CAS_VALIDATE_URL is set' do
    let(:environment) { { CAS_VALIDATE_URL: '/custom/serviceValidate' } }

    it_behaves_like 'an omniauth option', :service_validate_url, '/custom/serviceValidate'
  end

  context 'when CAS_CALLBACK_URL is set' do
    let(:environment) { { CAS_CALLBACK_URL: 'https://mastodon.example/auth/cas/callback' } }

    it_behaves_like 'an omniauth option', :callback_url, 'https://mastodon.example/auth/cas/callback'
  end

  context 'when CAS_LOGOUT_URL is set' do
    let(:environment) { { CAS_LOGOUT_URL: '/custom/logout' } }

    it_behaves_like 'an omniauth option', :logout_url, '/custom/logout'
  end

  context 'when CAS_LOGIN_URL is set' do
    let(:environment) { { CAS_LOGIN_URL: '/custom/login' } }

    it_behaves_like 'an omniauth option', :login_url, '/custom/login'
  end

  context 'when CAS_UID_FIELD is set' do
    let(:environment) { { CAS_UID_FIELD: 'custom_uid' } }

    it_behaves_like 'an omniauth option', :uid_field, 'custom_uid'
  end

  context 'when CAS_CA_PATH is set' do
    let(:environment) { { CAS_CA_PATH: '/custom/certificates' } }

    it_behaves_like 'an omniauth option', :ca_path, '/custom/certificates'
  end

  context 'when CAS_DISABLE_SSL_VERIFICATION is set' do
    let(:environment) { { CAS_DISABLE_SSL_VERIFICATION: value } }

    it_behaves_like 'a boolean omniauth option', :disable_ssl_verification
  end

  context 'when CAS_UID_KEY is set' do
    let(:environment) { { CAS_UID_KEY: 'custom_user' } }

    it_behaves_like 'an omniauth option', :uid_key, 'custom_user'
  end

  context 'when CAS_NAME_KEY is set' do
    let(:environment) { { CAS_NAME_KEY: 'custom_name' } }

    it_behaves_like 'an omniauth option', :name_key, 'custom_name'
  end

  context 'when CAS_EMAIL_KEY is set' do
    let(:environment) { { CAS_EMAIL_KEY: 'custom_email' } }

    it_behaves_like 'an omniauth option', :email_key, 'custom_email'
  end

  context 'when CAS_NICKNAME_KEY is set' do
    let(:environment) { { CAS_NICKNAME_KEY: 'custom_nickname' } }

    it_behaves_like 'an omniauth option', :nickname_key, 'custom_nickname'
  end

  context 'when CAS_FIRST_NAME_KEY is set' do
    let(:environment) { { CAS_FIRST_NAME_KEY: 'custom_first_name' } }

    it_behaves_like 'an omniauth option', :first_name_key, 'custom_first_name'
  end

  context 'when CAS_LAST_NAME_KEY is set' do
    let(:environment) { { CAS_LAST_NAME_KEY: 'custom_last_name' } }

    it_behaves_like 'an omniauth option', :last_name_key, 'custom_last_name'
  end

  context 'when CAS_LOCATION_KEY is set' do
    let(:environment) { { CAS_LOCATION_KEY: 'custom_location' } }

    it_behaves_like 'an omniauth option', :location_key, 'custom_location'
  end

  context 'when CAS_IMAGE_KEY is set' do
    let(:environment) { { CAS_IMAGE_KEY: 'custom_image' } }

    it_behaves_like 'an omniauth option', :image_key, 'custom_image'
  end

  context 'when CAS_PHONE_KEY is set' do
    let(:environment) { { CAS_PHONE_KEY: 'custom_phone' } }

    it_behaves_like 'an omniauth option', :phone_key, 'custom_phone'
  end

  context 'when CAS_SECURITY_ASSUME_EMAIL_IS_VERIFIED is set' do
    subject(:options) { Devise.omniauth_configs[:cas].options.fetch(:security) }

    let(:environment) { { CAS_SECURITY_ASSUME_EMAIL_IS_VERIFIED: value } }

    it_behaves_like 'a boolean omniauth option', :assume_email_is_verified
  end
end
