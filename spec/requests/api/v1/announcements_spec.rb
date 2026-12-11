# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'API V1 Announcements' do
  include_context 'with API authentication', oauth_scopes: 'read'

  let!(:announcement) { Fabricate(:announcement) }

  describe 'GET /api/v1/announcements' do
    context 'without token' do
      it 'returns http unprocessable entity' do
        get '/api/v1/announcements'

        expect(response).to have_http_status(422)
        expect(response.content_type)
          .to start_with('application/json')
      end
    end

    context 'with token' do
      let!(:unread_announcement) { Fabricate(:announcement) }

      before do
        Fabricate(:announcement_mute, announcement: announcement, account: user.account)
        Fabricate(:announcement_mute, announcement: unread_announcement)

        get '/api/v1/announcements', headers: headers
      end

      it 'returns http success' do
        expect(response).to have_http_status(200)
        expect(response.content_type)
          .to start_with('application/json')
      end

      it 'returns read state for the current account' do
        expect(response.parsed_body).to contain_exactly(
          a_hash_including('id' => announcement.id.to_s, 'read' => true),
          a_hash_including('id' => unread_announcement.id.to_s, 'read' => false)
        )
      end
    end
  end

  describe 'POST /api/v1/announcements/:id/dismiss' do
    context 'without token' do
      it 'returns http unauthorized' do
        post "/api/v1/announcements/#{announcement.id}/dismiss"

        expect(response).to have_http_status(401)
        expect(response.content_type)
          .to start_with('application/json')
      end
    end

    context 'with token' do
      let(:scopes) { 'write:accounts' }

      before do
        post "/api/v1/announcements/#{announcement.id}/dismiss", headers: headers
      end

      it 'dismisses announcement', :aggregate_failures do
        expect(response).to have_http_status(200)
        expect(response.content_type)
          .to start_with('application/json')
        expect(announcement.announcement_mutes.find_by(account: user.account)).to_not be_nil
      end
    end
  end
end
