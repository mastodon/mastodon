# frozen_string_literal: true

require 'rails_helper'

RSpec.describe REST::AnnouncementSerializer do
  subject do
    serialized_record_json(
      announcement,
      described_class,
      options: {
        scope: current_user,
        scope_name: :current_user,
      }.merge(serializer_options)
    )
  end

  let(:current_user) { Fabricate(:user) }
  let(:announcement) { Fabricate(:announcement, starts_at: 10.days.ago, published_at: 10.days.ago, ends_at: 5.days.from_now) }
  let(:serializer_options) { {} }

  shared_examples 'announcement read state' do
    context 'when the announcement has been dismissed' do
      before do
        Fabricate(:announcement_mute, announcement: announcement, account: current_user.account)
      end

      it 'is read' do
        expect(subject).to include('read' => true)
      end
    end

    context 'when the announcement has been dismissed by another account' do
      before do
        Fabricate(:announcement_mute, announcement: announcement)
      end

      it 'is unread' do
        expect(subject).to include('read' => false)
      end
    end
  end

  context 'without relationships' do
    it_behaves_like 'announcement read state'
  end

  context 'with relationships' do
    let(:serializer_options) { { announcement_relationships: AnnouncementRelationshipsPresenter.new([announcement], current_user.account_id) } }

    before do
      allow(announcement.announcement_mutes).to receive(:exists?).and_raise('Read state should use the presenter')
    end

    it_behaves_like 'announcement read state'
  end

  context 'without a current user' do
    let(:current_user) { nil }

    it 'omits read state' do
      expect(subject).to_not have_key('read')
    end
  end

  context 'when date fields are populated' do
    it 'parses as RFC 3339 datetime' do
      expect(subject)
        .to include(
          'starts_at' => match_api_datetime_format,
          'ends_at' => match_api_datetime_format,
          'published_at' => match_api_datetime_format,
          'updated_at' => match_api_datetime_format
        )
    end
  end
end
