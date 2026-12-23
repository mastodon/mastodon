# frozen_string_literal: true

require 'rails_helper'

RSpec.describe REST::InstanceSerializer do
  let(:serialization) { serialized_record_json(record, described_class) }
  let(:record) { InstancePresenter.new }

  describe 'usage' do
    it 'returns recent usage data' do
      expect(serialization['usage']).to eq({ 'users' => { 'active_month' => 0 } })
    end
  end

  describe 'configuration' do
    it 'returns the VAPID public key and account and collection limits' do
      expect(serialization.deep_symbolize_keys)
        .to include(
          configuration: include(
            vapid: {
              public_key: Rails.configuration.x.vapid.public_key,
            },
            accounts: include(max_pinned_statuses: StatusPinValidator::PIN_LIMIT),
            collections: {
              max_items: Collection::MAX_ITEMS,
              max_name_length: Collection::NAME_LENGTH_LOCAL_LIMIT,
              max_description_length: Collection::DESCRIPTION_LENGTH_LOCAL_LIMIT,
            }
          )
        )
    end

    it 'returns the list title length limit' do
      expect(serialization.deep_symbolize_keys)
        .to include(
          configuration: include(
            lists: { max_title_length: List::TITLE_LENGTH_LIMIT }
          )
        )
    end
  end

  describe '#wrapstodon' do
    subject { serialization.deep_symbolize_keys }

    context 'with enabled wrap' do
      before do
        Setting.wrapstodon = true
        travel_to('2026-12-12')
      end

      it { is_expected.to include(wrapstodon: be_a(Integer).and(eq(2026))) }
    end

    context 'with disabled wrap' do
      before { Setting.wrapstodon = false }

      it { is_expected.to include(wrapstodon: be_nil) }
    end
  end
end
