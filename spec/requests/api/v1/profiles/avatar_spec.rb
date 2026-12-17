# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Profile API Avatar' do
  include_context 'with API authentication'

  let(:scopes) { 'write:accounts' }

  let(:account) do
    Fabricate(
      :account,
      avatar: fixture_file_upload('avatar.gif', 'image/gif'),
      header: fixture_file_upload('attachment.jpg', 'image/jpeg'),
      avatar_description: 'My avatar is a picture of my favourite sheep'
    )
  end
  let(:user) { account.user }

  describe 'DELETE /api/v1/profile/avatar' do
    context 'with wrong scope' do
      before do
        delete '/api/v1/profile/avatar', headers: headers
      end

      it_behaves_like 'forbidden for wrong scope', 'read'
    end

    it 'returns http success and deletes the avatar, preserves the header, queues up distribution' do
      delete '/api/v1/profile/avatar', headers: headers

      expect(response)
        .to have_http_status(200)
      expect(response.media_type)
        .to eq('application/json')

      account.reload
      expect(account.avatar)
        .to_not exist
      expect(account.avatar_description)
        .to be_blank
      expect(account.header)
        .to exist
      expect(ActivityPub::UpdateDistributionWorker)
        .to have_enqueued_sidekiq_job(account.id)
    end
  end
end
