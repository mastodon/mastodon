# frozen_string_literal: true

module OmniauthConfigurationHelpers
  def load_omniauth_initializer
    load Rails.root.join('config', 'initializers', '3_omniauth.rb')
  end
end

RSpec.shared_context 'with omniauth configuration' do
  include OmniauthConfigurationHelpers

  let(:default_environment) { {} }
  let(:original_omniauth_configs) { Devise.omniauth_configs.dup }

  around do |example|
    original_omniauth_configs

    ClimateControl.modify default_environment.merge(environment) do
      example.run
    end
  ensure
    Devise.omniauth_configs.replace(original_omniauth_configs)
  end

  before do
    allow(Rails.application.config.middleware).to receive(:use).with(OmniAuth::Builder)
  end
end

RSpec.shared_examples 'an omniauth option' do |option, value|
  it 'configures the omniauth option with the environment value' do
    load_omniauth_initializer

    expect(options)
      .to include(option => value)
  end
end

RSpec.shared_examples 'a boolean omniauth option' do |option|
  context 'when true' do
    let(:value) { 'true' }

    it_behaves_like 'an omniauth option', option, true
  end

  context 'when false' do
    let(:value) { 'false' }

    it_behaves_like 'an omniauth option', option, false
  end

  context 'when another value' do
    let(:value) { '1' }

    it_behaves_like 'an omniauth option', option, false
  end
end
