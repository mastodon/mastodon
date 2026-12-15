# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Fasp::AddProviderService do
  subject { described_class.new }

  let(:stubbed_request) do
    stub_request(:get, "#{url}/.well-known/host-meta.json")
      .to_return_json(body: response, status:)
  end
  let(:url) { "https://#{hostname}" }
  let(:status) { 200 }

  context 'when given an invalid hostname' do
    it 'does not create a provider and returns false' do
      expect do
        expect(subject.perform('not_a_hostname!')).to be false
      end.to_not change(Fasp::Provider, :count)
    end
  end

  context 'when given the hostname of something that is not a FASP' do
    let(:hostname) { 'unrelated.example.com' }
    let(:response) { nil }
    let(:status) { 404 }

    before { stubbed_request }

    it 'does not create a provider and returns false' do
      expect do
        expect(subject.perform(hostname)).to be false
      end.to_not change(Fasp::Provider, :count)
      expect(stubbed_request).to have_been_made
    end
  end

  context 'when given a hostname with protocol' do
    let(:url) { 'http://unrelated.example.com' }
    let(:response) { nil }
    let(:status) { 404 }

    before { stubbed_request }

    it 'uses the given protocol to query the provider' do
      subject.perform(url)

      expect(stubbed_request).to have_been_made
    end
  end

  context 'when given the hostname of a provider with manual registration' do
    let(:hostname) { 'manual.fasp.example.com' }
    let(:response) do
      {
        'links' => [
          {
            'href' => "#{url}/fasp",
            'rel' => 'https://fasp.dev/ns#baseUrl',
            'titles' => {
              'default' => 'testfasp',
            },
          },
          {
            'href' => "#{url}/registration/new",
            'rel' => 'https://fasp.dev/ns#manualRegistration',
          },
        ],
      }
    end

    before { stubbed_request }

    it 'creates a provider with the discovered name, base_url and registration_url' do
      provider = nil

      expect do
        provider = subject.perform(hostname)
      end.to change(Fasp::Provider, :count).by(1)

      expect(provider.name).to eq 'testfasp'
      expect(provider.base_url).to eq 'https://manual.fasp.example.com/fasp'
      expect(provider.registration_url).to eq 'https://manual.fasp.example.com/registration/new'
      expect(provider).to be_known
    end
  end

  context 'when given the hostname of a provider with automatic registration' do
    let(:hostname) { 'auto.fasp.example.com' }
    let(:response) do
      {
        'links' => [
          {
            'href' => "#{url}/fasp",
            'rel' => 'https://fasp.dev/ns#baseUrl',
            'titles' => {
              'default' => 'testfasp',
            },
          },
        ],
      }
    end

    before { stubbed_request }

    it 'creates a provider with the discovered name and base_url' do
      provider = nil

      expect do
        provider = subject.perform(hostname)
      end.to change(Fasp::Provider, :count).by(1)

      expect(provider.name).to eq 'testfasp'
      expect(provider.base_url).to eq 'https://auto.fasp.example.com/fasp'
      expect(provider.registration_url).to be_nil
      expect(provider).to be_known
    end
  end

  context 'when given the hostname of a provider without a proper title/name' do
    let(:hostname) { 'auto.fasp.example.com' }
    let(:response) do
      {
        'links' => [
          {
            'href' => "#{url}/fasp",
            'rel' => 'https://fasp.dev/ns#baseUrl',
          },
        ],
      }
    end

    before { stubbed_request }

    it 'creates a provider with the discovered base_url and uses the hostname as name' do
      provider = nil

      expect do
        provider = subject.perform(hostname)
      end.to change(Fasp::Provider, :count).by(1)

      expect(provider.name).to eq 'auto.fasp.example.com'
      expect(provider.base_url).to eq 'https://auto.fasp.example.com/fasp'
      expect(provider.registration_url).to be_nil
      expect(provider).to be_known
    end
  end
end
