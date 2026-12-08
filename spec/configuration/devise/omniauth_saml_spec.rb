# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Devise OmniAuth SAML configuration', type: :feature do
  subject(:options) { Devise.omniauth_configs[:saml].options }

  include_context 'with omniauth configuration'

  before do
    allow(Rails.configuration.x.omniauth).to receive_messages(cas_enabled?: false, saml_enabled?: true, oidc_enabled?: false)
  end

  shared_examples 'a SAML setting' do |option, value|
    it_behaves_like 'an omniauth option', option, value

    it 'passes the option to the SAML library settings' do
      load_omniauth_initializer

      expect(OneLogin::RubySaml::Settings.new(options))
        .to have_attributes(option => value)
    end
  end

  context 'when SAML_DISPLAY_NAME is set' do
    let(:environment) { { SAML_DISPLAY_NAME: 'Example SAML' } }

    it_behaves_like 'an omniauth option', :display_name, 'Example SAML'
  end

  context 'when SAML_ACS_URL is set' do
    let(:environment) { { SAML_ACS_URL: 'https://mastodon.example/auth/saml/callback' } }

    it_behaves_like 'a SAML setting', :assertion_consumer_service_url, 'https://mastodon.example/auth/saml/callback'
  end

  context 'when SAML_ISSUER is set' do
    let(:environment) { { SAML_ISSUER: 'https://mastodon.example' } }

    it_behaves_like 'a SAML setting', :issuer, 'https://mastodon.example'
  end

  context 'when SAML_IDP_SSO_TARGET_URL is set' do
    let(:environment) { { SAML_IDP_SSO_TARGET_URL: 'https://saml.example/sso' } }

    it_behaves_like 'a SAML setting', :idp_sso_target_url, 'https://saml.example/sso'
  end

  context 'when SAML_IDP_SSO_TARGET_PARAMS is set' do
    let(:environment) { { SAML_IDP_SSO_TARGET_PARAMS: '{"login_hint":"LoginHint"}' } }

    it_behaves_like 'an omniauth option', :idp_sso_service_url_runtime_params, { 'login_hint' => 'LoginHint' }
  end

  context 'when SAML_IDP_CERT is set' do
    let(:environment) { { SAML_IDP_CERT: 'example-idp-certificate' } }

    it_behaves_like 'a SAML setting', :idp_cert, 'example-idp-certificate'
  end

  context 'when SAML_IDP_CERT_FINGERPRINT is set' do
    let(:environment) { { SAML_IDP_CERT_FINGERPRINT: '12:34:56:78:9A:BC:DE:F0' } }

    it_behaves_like 'a SAML setting', :idp_cert_fingerprint, '12:34:56:78:9A:BC:DE:F0'
  end

  context 'when SAML_IDP_CERT_FINGERPRINT_VALIDATOR is set' do
    let(:environment) { { SAML_IDP_CERT_FINGERPRINT_VALIDATOR: '->(fingerprint) { fingerprint == "12:34" }' } }

    it 'configures a callable fingerprint validator' do
      load_omniauth_initializer

      expect(OneLogin::RubySaml::Settings.new(options))
        .to have_attributes(idp_cert_fingerprint_validator: respond_to(:call))
    end
  end

  context 'when SAML_NAME_IDENTIFIER_FORMAT is set' do
    let(:environment) { { SAML_NAME_IDENTIFIER_FORMAT: 'urn:oasis:names:tc:SAML:2.0:nameid-format:persistent' } }

    it_behaves_like 'a SAML setting', :name_identifier_format, 'urn:oasis:names:tc:SAML:2.0:nameid-format:persistent'
  end

  context 'when SAML_CERT is set' do
    let(:environment) { { SAML_CERT: 'example-sp-certificate' } }

    it_behaves_like 'a SAML setting', :certificate, 'example-sp-certificate'
  end

  context 'when SAML_PRIVATE_KEY is set' do
    let(:environment) { { SAML_PRIVATE_KEY: 'example-sp-private-key' } }

    it_behaves_like 'a SAML setting', :private_key, 'example-sp-private-key'
  end

  context 'with security options' do
    subject(:options) { Devise.omniauth_configs[:saml].options.fetch(:security) }

    context 'when SAML_SECURITY_WANT_ASSERTION_SIGNED is set' do
      let(:environment) { { SAML_SECURITY_WANT_ASSERTION_SIGNED: value } }

      it_behaves_like 'a boolean omniauth option', :want_assertions_signed
    end

    context 'when SAML_SECURITY_WANT_ASSERTION_ENCRYPTED is set' do
      let(:environment) { { SAML_SECURITY_WANT_ASSERTION_ENCRYPTED: value } }

      it_behaves_like 'a boolean omniauth option', :want_assertions_encrypted
    end

    context 'when SAML_SECURITY_ASSUME_EMAIL_IS_VERIFIED is set' do
      let(:environment) { { SAML_SECURITY_ASSUME_EMAIL_IS_VERIFIED: value } }

      it_behaves_like 'a boolean omniauth option', :assume_email_is_verified
    end
  end

  context 'with attribute statements' do
    subject(:options) { Devise.omniauth_configs[:saml].options.fetch(:attribute_statements) }

    context 'when SAML_ATTRIBUTES_STATEMENTS_UID is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_UID: 'custom_uid' } }

      it_behaves_like 'an omniauth option', :uid, ['custom_uid']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_EMAIL is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_EMAIL: 'custom_email' } }

      it_behaves_like 'an omniauth option', :email, ['custom_email']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_FULL_NAME is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_FULL_NAME: 'custom_name' } }

      it_behaves_like 'an omniauth option', :full_name, ['custom_name']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_FIRST_NAME is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_FIRST_NAME: 'custom_first_name' } }

      it_behaves_like 'an omniauth option', :first_name, ['custom_first_name']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_LAST_NAME is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_LAST_NAME: 'custom_last_name' } }

      it_behaves_like 'an omniauth option', :last_name, ['custom_last_name']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_VERIFIED is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_VERIFIED: 'custom_verified' } }

      it_behaves_like 'an omniauth option', :verified, ['custom_verified']
    end

    context 'when SAML_ATTRIBUTES_STATEMENTS_VERIFIED_EMAIL is set' do
      let(:environment) { { SAML_ATTRIBUTES_STATEMENTS_VERIFIED_EMAIL: 'custom_verified_email' } }

      it_behaves_like 'an omniauth option', :verified_email, ['custom_verified_email']
    end
  end

  context 'when SAML_UID_ATTRIBUTE is set' do
    let(:environment) { { SAML_UID_ATTRIBUTE: 'custom_uid' } }

    it_behaves_like 'an omniauth option', :uid_attribute, 'custom_uid'
  end

  context 'when SAML_ALLOWED_CLOCK_DRIFT is set' do
    let(:environment) { { SAML_ALLOWED_CLOCK_DRIFT: '30' } }

    it_behaves_like 'an omniauth option', :allowed_clock_drift, '30'
  end
end
