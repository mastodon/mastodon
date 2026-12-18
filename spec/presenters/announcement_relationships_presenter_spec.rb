# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AnnouncementRelationshipsPresenter do
  let(:announcements) { Fabricate.times 2, :announcement }
  let(:account) { Fabricate(:account) }
  let(:current_account_id) { account.id }

  describe '#read_map' do
    subject { described_class.new(announcements, current_account_id).read_map }

    context 'with a current account' do
      before do
        Fabricate(:announcement_mute, announcement: announcements.first, account: account)
        Fabricate(:announcement_mute, announcement: announcements.last)
        Fabricate(:announcement_mute, account: account)
      end

      it { is_expected.to eq(announcements.first.id => true) }
    end

    context 'without a current account' do
      let(:current_account_id) { nil }

      it { is_expected.to eq({}) }
    end

    context 'without announcements' do
      let(:announcements) { [] }

      it { is_expected.to eq({}) }
    end
  end
end
