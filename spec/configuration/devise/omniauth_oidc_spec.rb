# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Devise OmniAuth OIDC configuration', type: :feature do
  subject(:options) { Devise.omniauth_configs[:openid_connect].options }

  include_context 'with omniauth configuration'

  let(:default_environment) { { OIDC_SCOPE: 'openid' } }

  before do
    allow(Rails.configuration.x.omniauth).to receive_messages(cas_enabled?: false, saml_enabled?: false, oidc_enabled?: true)
  end

  context 'when OIDC_DISPLAY_NAME is set' do
    let(:environment) { { OIDC_DISPLAY_NAME: 'Example OIDC' } }

    it_behaves_like 'an omniauth option', :display_name, 'Example OIDC'
  end

  context 'when OIDC_ISSUER is set' do
    let(:environment) { { OIDC_ISSUER: 'https://oidc.example' } }

    it_behaves_like 'an omniauth option', :issuer, 'https://oidc.example'
  end

  context 'when OIDC_DISCOVERY is set' do
    let(:environment) { { OIDC_DISCOVERY: value } }

    it_behaves_like 'a boolean omniauth option', :discovery
  end

  context 'when OIDC_CLIENT_AUTH_METHOD is set' do
    let(:environment) { { OIDC_CLIENT_AUTH_METHOD: 'basic' } }

    it_behaves_like 'an omniauth option', :client_auth_method, 'basic'
  end

  context 'when OIDC_SCOPE is set' do
    let(:environment) { { OIDC_SCOPE: 'openid,profile,email' } }

    it_behaves_like 'an omniauth option', :scope, %i(openid profile email)
  end

  context 'when OIDC_RESPONSE_TYPE is set' do
    let(:environment) { { OIDC_RESPONSE_TYPE: 'id_token' } }

    it_behaves_like 'an omniauth option', :response_type, 'id_token'
  end

  context 'when OIDC_RESPONSE_MODE is set' do
    let(:environment) { { OIDC_RESPONSE_MODE: 'form_post' } }

    it_behaves_like 'an omniauth option', :response_mode, 'form_post'
  end

  context 'when OIDC_DISPLAY is set' do
    let(:environment) { { OIDC_DISPLAY: 'popup' } }

    it_behaves_like 'an omniauth option', :display, 'popup'
  end

  context 'when OIDC_PROMPT is set' do
    let(:environment) { { OIDC_PROMPT: 'consent' } }

    it_behaves_like 'an omniauth option', :prompt, 'consent'
  end

  context 'when OIDC_USE_PKCE is set' do
    let(:environment) { { OIDC_USE_PKCE: value } }

    it_behaves_like 'a boolean omniauth option', :pkce
  end

  context 'when OIDC_SEND_NONCE is set' do
    let(:environment) { { OIDC_SEND_NONCE: value } }

    it_behaves_like 'a boolean omniauth option', :send_nonce
  end

  context 'when OIDC_SEND_SCOPE_TO_TOKEN_ENDPOINT is set' do
    let(:environment) { { OIDC_SEND_SCOPE_TO_TOKEN_ENDPOINT: value } }

    it_behaves_like 'a boolean omniauth option', :send_scope_to_token_endpoint
  end

  context 'when OIDC_IDP_LOGOUT_REDIRECT_URI is set' do
    let(:environment) { { OIDC_IDP_LOGOUT_REDIRECT_URI: 'https://mastodon.example/logged_out' } }

    it_behaves_like 'an omniauth option', :post_logout_redirect_uri, 'https://mastodon.example/logged_out'
  end

  context 'when OIDC_UID_FIELD is set' do
    let(:environment) { { OIDC_UID_FIELD: 'custom_uid' } }

    it_behaves_like 'an omniauth option', :uid_field, 'custom_uid'
  end

  context 'with client options' do
    subject(:options) { Devise.omniauth_configs[:openid_connect].options.fetch(:client_options) }

    context 'when OIDC_CLIENT_ID is set' do
      let(:environment) { { OIDC_CLIENT_ID: 'example-client' } }

      it_behaves_like 'an omniauth option', :identifier, 'example-client'
    end

    context 'when OIDC_CLIENT_SECRET is set' do
      let(:environment) { { OIDC_CLIENT_SECRET: 'example-client-secret' } }

      it_behaves_like 'an omniauth option', :secret, 'example-client-secret'
    end

    context 'when OIDC_REDIRECT_URI is set' do
      let(:environment) { { OIDC_REDIRECT_URI: 'https://mastodon.example/auth/openid_connect/callback' } }

      it_behaves_like 'an omniauth option', :redirect_uri, 'https://mastodon.example/auth/openid_connect/callback'
    end

    context 'when OIDC_HTTP_SCHEME is set' do
      let(:environment) { { OIDC_HTTP_SCHEME: 'http' } }

      it_behaves_like 'an omniauth option', :scheme, 'http'
    end

    context 'when OIDC_HOST is set' do
      let(:environment) { { OIDC_HOST: 'oidc.example' } }

      it_behaves_like 'an omniauth option', :host, 'oidc.example'
    end

    context 'when OIDC_PORT is set' do
      let(:environment) { { OIDC_PORT: '8443' } }

      it_behaves_like 'an omniauth option', :port, '8443'
    end

    context 'when OIDC_AUTH_ENDPOINT is set' do
      let(:environment) { { OIDC_AUTH_ENDPOINT: '/custom/authorize' } }

      it_behaves_like 'an omniauth option', :authorization_endpoint, '/custom/authorize'
    end

    context 'when OIDC_TOKEN_ENDPOINT is set' do
      let(:environment) { { OIDC_TOKEN_ENDPOINT: '/custom/token' } }

      it_behaves_like 'an omniauth option', :token_endpoint, '/custom/token'
    end

    context 'when OIDC_USER_INFO_ENDPOINT is set' do
      let(:environment) { { OIDC_USER_INFO_ENDPOINT: '/custom/userinfo' } }

      it_behaves_like 'an omniauth option', :userinfo_endpoint, '/custom/userinfo'
    end

    context 'when OIDC_JWKS_URI is set' do
      let(:environment) { { OIDC_JWKS_URI: 'https://oidc.example/custom/jwks' } }

      it_behaves_like 'an omniauth option', :jwks_uri, 'https://oidc.example/custom/jwks'
    end

    context 'when OIDC_END_SESSION_ENDPOINT is set' do
      let(:environment) { { OIDC_END_SESSION_ENDPOINT: 'https://oidc.example/custom/logout' } }

      it_behaves_like 'an omniauth option', :end_session_endpoint, 'https://oidc.example/custom/logout'
    end
  end

  context 'when OIDC_SECURITY_ASSUME_EMAIL_IS_VERIFIED is set' do
    subject(:options) { Devise.omniauth_configs[:openid_connect].options.fetch(:security) }

    let(:environment) { { OIDC_SECURITY_ASSUME_EMAIL_IS_VERIFIED: value } }

    it_behaves_like 'a boolean omniauth option', :assume_email_is_verified
  end
end
