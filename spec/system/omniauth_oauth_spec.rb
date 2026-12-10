# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Using OAuth with external authentication' do
  subject { visit oauth_authorization_path(authorization_params) }

  let(:user) { Fabricate(:user, email: 'user@host.example') }
  let(:application) { Fabricate(:application, redirect_uri: about_url(host: Rails.application.config.x.local_domain), scopes: 'read') }
  let(:authorization_params) do
    { client_id: application.uid, response_type: 'code', redirect_uri: application.redirect_uri, scope: 'read' }
  end
  let(:access_grant) { Doorkeeper::AccessGrant.find_by!(application: application, resource_owner_id: user.id) }

  shared_examples 'an external authentication OAuth flow' do |provider|
    before do
      Fabricate(:identity, user: user, uid: '123', provider: provider)

      allow(OmniAuth.config).to receive(:mock_auth).and_return(OmniAuth.config.mock_auth.dup)
      mock_omniauth(provider, {
        provider: provider.to_s,
        uid: '123',
        info: {
          verified: 'true',
          email: user.email,
        },
      })
    end

    it 'returns to the authorization request and grants access when accepted' do
      subject

      expect(page).to have_title(I18n.t('auth.login'))

      find("a.button-#{provider}").click

      expect(page)
        .to have_current_path(oauth_authorization_path(authorization_params))
        .and have_text(I18n.t('doorkeeper.authorizations.buttons.authorize'))

      expect { click_on I18n.t('doorkeeper.authorizations.buttons.authorize') }
        .to change { Doorkeeper::AccessGrant.exists?(application: application, resource_owner_id: user.id) }
        .from(false).to(true)

      expect(page).to have_current_path("#{application.redirect_uri}?code=#{access_grant.token}", url: true)
    end
  end

  context 'with OpenID Connect', if: Rails.configuration.x.omniauth.oidc_enabled? && ENV['OIDC_SCOPE'].present? do
    it_behaves_like 'an external authentication OAuth flow', :openid_connect
  end

  context 'with CAS', if: Rails.configuration.x.omniauth.cas_enabled? do
    it_behaves_like 'an external authentication OAuth flow', :cas
  end

  context 'with SAML', if: Rails.configuration.x.omniauth.saml_enabled? do
    it_behaves_like 'an external authentication OAuth flow', :saml
  end
end
