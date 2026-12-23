# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::ActionLogFilter do
  describe described_class::ACTION_TYPE_MAP do
    subject { described_class }

    it 'matches the available dropdown labels' do
      expect(subject.keys)
        .to match_array(I18n.t('admin.action_logs.action_types', locale: :en).keys)
    end

    it 'has messages for each recorded action and target type' do
      subject.each_value do |type|
        key = "admin.action_logs.actions.#{type[:action]}_#{type[:target_type].underscore}_html"

        expect(I18n.exists?(key, :en)).to be(true), "Missing translation: #{key}"
      end
    end
  end

  describe '.target_types' do
    it 'returns unique target types with titleized fallback labels' do
      types = described_class.target_types

      expect(types).to include(
        ['Collection', 'Collection'],
        ['Custom Emoji', 'CustomEmoji'],
        ['Moderation Subscription', 'ModerationSubscription'],
        ['User Role', 'UserRole']
      )
      expect(types).to eq(types.uniq)
    end

    it 'uses translated singular model names' do
      allow(CustomEmoji.model_name).to receive(:human)
        .with(default: 'Custom Emoji')
        .and_return('Emoji')

      expect(described_class.target_types).to include(['Emoji', 'CustomEmoji'])
    end
  end

  describe '.action_types' do
    it 'returns only actions for the selected target type with translated labels' do
      expect(described_class.action_types('Announcement')).to contain_exactly(
        ['Create Announcement', :create_announcement],
        ['Delete Announcement', :destroy_announcement],
        ['Update Announcement', :update_announcement]
      )
    end

    it 'returns no actions for an unknown target type' do
      expect(described_class.action_types('Unknown')).to be_empty
    end
  end

  describe '#results' do
    let!(:create_log) { Fabricate(:action_log, target_type: 'Announcement', action: 'create') }
    let!(:update_log) { Fabricate(:action_log, target_type: 'Announcement', action: 'update') }
    let!(:emoji_log) { Fabricate(:action_log, target_type: 'CustomEmoji', action: 'create') }

    it 'filters by target type' do
      expect(described_class.new(target_type: 'Announcement').results)
        .to contain_exactly(create_log, update_log)
    end

    it 'combines target type and action filters' do
      expect(described_class.new(target_type: 'Announcement', action_type: 'create_announcement').results)
        .to contain_exactly(create_log)
    end

    it 'ignores an action belonging to a different target type' do
      expect(described_class.new(target_type: 'Announcement', action_type: 'create_custom_emoji').results)
        .to contain_exactly(create_log, update_log)
    end

    it 'ignores a stale action when the target type is cleared' do
      expect(described_class.new(target_type: '', action_type: 'create_announcement').results)
        .to contain_exactly(create_log, update_log, emoji_log)
    end

    it 'allows an action filter without a target type parameter' do
      expect(described_class.new(action_type: 'create_announcement').results)
        .to contain_exactly(create_log)
    end

    it 'combines target type and acting account filters' do
      expect(described_class.new(target_type: 'Announcement', account_id: update_log.account_id).results)
        .to contain_exactly(update_log)
    end
  end
end
