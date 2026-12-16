# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Fasp::Provider do
  include ProviderRequestHelper

  describe '#capability_enabled?' do
    subject { Fabricate(:confirmed_fasp, state:, fasp_capabilities:) }

    let(:fasp_capabilities) do
      [
        Fabricate.build(:fasp_capability, name: 'one', enabled: false),
        Fabricate.build(:fasp_capability, name: 'two', enabled: true),
      ]
    end

    context 'when the provider is not in use' do
      let(:state) { :known }

      it 'always returns false' do
        expect(subject).to_not be_capability_enabled('one')
        expect(subject).to_not be_capability_enabled('two')
      end
    end

    context 'when the provider is in use' do
      let(:state) { :in_use }

      it 'returns true for enabled and false for disabled or missing capabilities' do
        expect(subject).to_not be_capability_enabled('one')
        expect(subject).to be_capability_enabled('two')
        expect(subject).to_not be_capability_enabled('three')
      end
    end
  end

  describe '#server_private_key' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns an OpenSSL::PKey::PKey' do
      expect(subject.server_private_key).to be_a OpenSSL::PKey::PKey
    end
  end

  describe '#server_public_key_base64' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns the server public key base64 encoded' do
      expect(subject.server_public_key_base64).to eq 'T2RHkakkqAOWEMRYv9OY7LGsuIcAdmBlxuXOKax6sjw='
    end
  end

  describe '#provider_public_key_base64=' do
    subject { Fabricate(:confirmed_fasp) }

    it 'allows setting the provider public key from a base64 encoded raw key' do
      subject.provider_public_key_base64 = '9qgjOfWRhozWc9dwx5JmbshizZ7TyPBhYk9+b5tE3e4='

      expect(subject.provider_public_key_pem).to eq "-----BEGIN PUBLIC KEY-----\nMCowBQYDK2VwAyEA9qgjOfWRhozWc9dwx5JmbshizZ7TyPBhYk9+b5tE3e4=\n-----END PUBLIC KEY-----\n"
    end
  end

  describe '#provider_public_key' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns an OpenSSL::PKey::PKey' do
      expect(subject.provider_public_key).to be_a OpenSSL::PKey::PKey
    end
  end

  describe '#provider_public_key_raw' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns a string comprised of raw bytes' do
      expect(subject.provider_public_key_raw).to be_a String
      expect(subject.provider_public_key_raw.encoding).to eq Encoding::BINARY
    end
  end

  describe '#provider_public_key_fingerprint' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns a base64 encoded sha256 hash of the public key' do
      expect(subject.provider_public_key_fingerprint).to eq '/AmW9EMlVq4o+Qcu9lNfTE8Ss/v9+evMPtyj2R437qE='
    end
  end

  describe '#url' do
    subject { Fabricate(:confirmed_fasp, base_url: 'https://myprovider.example.com/fasp_base/') }

    it 'returns a full URL for a given path' do
      url = subject.url('/test_path')
      expect(url).to eq 'https://myprovider.example.com/fasp_base/test_path'
    end
  end

  describe '#update_info!' do
    subject { Fabricate(:confirmed_fasp, base_url: 'https://myprov.example.com/fasp/') }

    before do
      stub_provider_request(subject,
                            path: '/provider_info',
                            response_body: {
                              capabilities: [
                                { id: 'debug', version: '0.1' },
                              ],
                              contactEmail: 'newcontact@example.com',
                              fediverseAccount: '@newfedi@social.example.com',
                              privacyPolicy: 'https::///example.com/privacy',
                              signInUrl: 'https://myprov.example.com/sign_in',
                            })
    end

    it 'updates the provider' do
      subject.update_info!

      expect(subject.contact_email).to eq 'newcontact@example.com'
      expect(subject.fediverse_account).to eq '@newfedi@social.example.com'
      expect(subject.privacy_policy).to eq 'https::///example.com/privacy'
      expect(subject.sign_in_url).to eq 'https://myprov.example.com/sign_in'
      expect(subject).to be_persisted
      expect(subject.fasp_capabilities).to be_present
    end
  end

  describe '#delivery_failure_tracker' do
    subject { Fabricate(:confirmed_fasp) }

    it 'returns a `DeliverFailureTracker` instance' do
      expect(subject.delivery_failure_tracker).to be_a(DeliveryFailureTracker)
    end
  end

  describe '#available?' do
    subject { Fabricate(:confirmed_fasp, delivery_last_failed_at:) }

    let(:delivery_last_failed_at) { nil }

    before do
      allow(subject.delivery_failure_tracker).to receive(:available?).and_return(available)
    end

    context 'when the delivery failure tracker reports it is available' do
      let(:available) { true }

      it 'returns true' do
        expect(subject.available?).to be true
      end
    end

    context 'when the delivery failure tracker reports it is unavailable' do
      let(:available) { false }

      context 'when the last failure was more than one hour ago' do
        let(:delivery_last_failed_at) { 61.minutes.ago }

        it 'returns true' do
          expect(subject.available?).to be true
        end
      end

      context 'when the last failure is very recent' do
        let(:delivery_last_failed_at) { 5.minutes.ago }

        it 'returns false' do
          expect(subject.available?).to be false
        end
      end
    end
  end

  describe '#update_availability!' do
    subject { Fabricate(:confirmed_fasp, delivery_last_failed_at:) }

    before do
      allow(subject.delivery_failure_tracker).to receive(:available?).and_return(available)
    end

    context 'when `delivery_last_failed_at` is `nil`' do
      let(:delivery_last_failed_at) { nil }

      context 'when the delivery failure tracker reports it is available' do
        let(:available) { true }

        it 'does not update the provider' do
          subject.update_availability!

          expect(subject.saved_changes?).to be false
        end
      end

      context 'when the delivery failure tracker reports it is unavailable' do
        let(:available) { false }

        it 'sets `delivery_last_failed_at` to the current time' do
          freeze_time

          subject.update_availability!

          expect(subject.delivery_last_failed_at).to eq Time.zone.now
        end
      end
    end

    context 'when `delivery_last_failed_at` is present' do
      context 'when the delivery failure tracker reports it is available' do
        let(:available) { true }
        let(:delivery_last_failed_at) { 5.minutes.ago }

        it 'sets `delivery_last_failed_at` to `nil`' do
          subject.update_availability!

          expect(subject.delivery_last_failed_at).to be_nil
        end
      end

      context 'when the delivery failure tracker reports it is unavailable' do
        let(:available) { false }
        let(:delivery_last_failed_at) { 5.minutes.ago }

        it 'updates `delivery_last_failed_at` to the current time' do
          freeze_time

          subject.update_availability!

          expect(subject.delivery_last_failed_at).to eq Time.zone.now
        end
      end
    end
  end

  describe '#registration_url_with_return_parameter' do
    subject { provider.registration_url_with_return_parameter }

    context 'when no registration url is set' do
      let(:provider) { Fabricate.build(:fasp_provider) }

      it { is_expected.to be_nil }
    end

    context 'when registration url has no query component' do
      let(:provider) { Fabricate(:fasp_provider, registration_url: 'https://example.com/reg') }

      it 'appends a query with a return id' do
        url = Addressable::URI.parse(subject)

        expect(url.query_values.size).to eq 1
        expect(url.query_values.keys.first).to eq 'return_id'
      end
    end

    context 'when registration url already has a query component' do
      let(:provider) { Fabricate(:fasp_provider, registration_url: 'https://example.com/reg?p=23') }

      it 'appends return id to existing query' do
        url = Addressable::URI.parse(subject)

        expect(url.query_values.keys).to contain_exactly('p', 'return_id')
      end
    end
  end
end
