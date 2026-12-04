# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings Attributions' do
  let(:user) { Fabricate(:user) }

  before { sign_in user }

  describe 'PUT /settings/attribution' do
    it 'gracefully handles invalid nested params' do
      put settings_attribution_path(account: 'invalid')

      expect(response)
        .to have_http_status(400)
    end
  end
end
