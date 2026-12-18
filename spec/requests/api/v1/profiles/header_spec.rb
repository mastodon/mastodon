# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Profile API Header' do
  include_context 'with API authentication'

  let(:scopes) { 'write:accounts' }

  let(:account) do
    Fabricate(
      :account,
      avatar: fixture_file_upload('avatar.gif', 'image/gif'),
      header: fixture_file_upload('attachment.jpg', 'image/jpeg'),
      header_description: 'My header is a picture of my favourite sunset'
    )
  end
  let(:user) { account.user }

  describe 'DELETE /api/v1/profile/header' do
    context 'with wrong scope' do
      before do
        delete '/api/v1/profile/header', headers: headers
      end

      it_behaves_like 'forbidden for wrong scope', 'read'
    end

    it 'returns http success, preserves the avatar, deletes the header, queues up distribution' do
      delete '/api/v1/profile/header', headers: headers

      expect(response)
        .to have_http_status(200)
      expect(response.media_type)
        .to eq('application/json')

      account.reload
      expect(account.avatar)
        .to exist
      expect(account.header)
        .to_not exist
      expect(account.header_description)
        .to be_blank
      expect(ActivityPub::UpdateDistributionWorker)
        .to have_enqueued_sidekiq_job(account.id)
    end
  end
end
