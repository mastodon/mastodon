# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Fasp::EnableProviderService do
  include ProviderRequestHelper

  subject { described_class.new }

  let(:stubbed_request) do
    stub_request(:post, provider.url('/registration'))
      .to_return_json(body: response, status:)
  end
  let(:provider) { Fabricate(:fasp_provider) }

  before { stubbed_request }

  context 'when provider requires manual registration first' do
    let(:response) do
      { 'manualRegistration' => 'https://fasp.example.com/sign-up' }
    end
    let(:status) { 403 }

    it 'updates the provider with the registration URL but keeps its state' do
      subject.perform(provider)

      expect(provider.registration_url).to eq 'https://fasp.example.com/sign-up'
      expect(provider).to be_known
      expect(stubbed_request).to have_been_made
    end
  end

  context 'when provider rejects registration' do
    let(:response) { nil }
    let(:status) { 404 }

    it 'does not change the provider and returns false' do
      result = subject.perform(provider)

      expect(result).to be false
      expect(provider).to be_known
      expect(stubbed_request).to have_been_made
    end
  end

  context 'when registration is successful' do
    let(:response) do
      {
        'serverId' => 'server23',
        'publicKey' => 'FmqHN0Pe/lUCKFfysY/eSBuFBi2ezDIv5z6gWl24uVc=',
      }
    end
    let(:status) { 201 }

    before do
      stub_provider_request(provider,
                            path: '/provider_info',
                            response_body: {
                              capabilities: [
                                { id: 'debug', version: '0.1' },
                              ],
                              contactEmail: 'newcontact@example.com',
                              fediverseAccount: '@newfedi@social.example.com',
                              privacyPolicy: 'https::///example.com/privacy',
                              signInUrl: 'https://myprov.example.com/sign_in',
                            },
                            private_key: 'MyoBc1XBP3qMklk0ynhj6diTQRtVKIRmBQtuFDy+XDs=')
    end

    it 'updates the provider accordingly' do
      subject.perform(provider)

      expect(provider.provider_public_key_pem).to eq "-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEAFmqHN0Pe/lUCKFfysY/eSBuFBi2ezDIv5z6gWl24uVc=\n-----END PUBLIC KEY-----\n"
      expect(provider.server_private_key_pem).to be_present
      expect(provider.remote_identifier).to eq 'server23'
      expect(provider).to be_in_use
      expect(stubbed_request).to have_been_made
    end
  end
end
