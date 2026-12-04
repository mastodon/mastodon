# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doorkeeper::Application do
  describe 'Associations' do
    it { is_expected.to have_many(:created_users).class_name('User').inverse_of(:created_by_application).with_foreign_key(:created_by_application_id) }
  end

  describe 'Validations' do
    subject { Fabricate :application }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:uid) }

    it { is_expected.to validate_length_of(:name).is_at_most(described_class::APP_NAME_LIMIT) }
    it { is_expected.to validate_length_of(:redirect_uri).is_at_most(described_class::APP_REDIRECT_URI_LIMIT) }
    it { is_expected.to validate_length_of(:website).is_at_most(described_class::APP_WEBSITE_LIMIT) }
  end

  describe '#uses_default_scopes?' do
    subject { Fabricate.build(:application, scopes:).uses_default_scopes? }

    let(:scopes) { Doorkeeper.config.default_scopes.to_s }

    context 'with the configured defaults' do
      it { is_expected.to be true }
    end

    it 'matches the configured defaults after reloading a saved application' do
      application = Fabricate(:application, scopes:)

      expect(application.reload.uses_default_scopes?).to be true
    end

    context 'when multiple default scopes are configured' do
      before do
        allow(Doorkeeper.config)
          .to receive(:default_scopes)
          .and_return(Doorkeeper::OAuth::Scopes.from_string('read write'))
      end

      context 'with matching scopes' do
        let(:scopes) { 'read write' }

        it { is_expected.to be true }
      end

      context 'with matching scopes in a different order' do
        let(:scopes) { 'write read' }

        it { is_expected.to be true }
      end

      context 'with duplicate scopes' do
        let(:scopes) { 'read write read' }

        it { is_expected.to be true }
      end

      context 'with missing scopes' do
        let(:scopes) { 'read' }

        it { is_expected.to be false }
      end

      context 'with additional scopes' do
        let(:scopes) { 'read write follow' }

        it { is_expected.to be false }
      end

      context 'with different scopes' do
        let(:scopes) { 'profile' }

        it { is_expected.to be false }
      end

      context 'with no scopes' do
        let(:scopes) { '' }

        it { is_expected.to be false }
      end

      context 'with nil scopes' do
        let(:scopes) { nil }

        it { is_expected.to be false }
      end
    end
  end

  describe '#redirect_uris' do
    subject { Fabricate.build(:application, redirect_uri:).redirect_uris }

    context 'with single value' do
      let(:redirect_uri) { 'https://test.example/one' }

      it { is_expected.to be_an(Array).and(eq(['https://test.example/one'])) }
    end

    context 'with multiple values' do
      let(:redirect_uri) { "https://test.example/one\nhttps://test.example/two" }

      it { is_expected.to be_an(Array).and(eq(['https://test.example/one', 'https://test.example/two'])) }
    end
  end

  describe '#confirmation_redirect_uri' do
    subject { Fabricate.build(:application, redirect_uri:).confirmation_redirect_uri }

    context 'with single value' do
      let(:redirect_uri) { 'https://test.example/one    ' }

      it { is_expected.to eq('https://test.example/one') }
    end

    context 'with multiple values' do
      let(:redirect_uri) { "https://test.example/one     \nhttps://test.example/two           " }

      it { is_expected.to eq('https://test.example/one') }
    end
  end
end
