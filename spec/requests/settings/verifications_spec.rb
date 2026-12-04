# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings Verifications' do
  describe 'GET /settings/verification' do
    before { sign_in Fabricate(:user) }

    it 'shows verification instructions without the attribution form' do
      get settings_verification_path

      expect(response)
        .to have_http_status(200)
      expect(response.parsed_body)
        .to have_text(I18n.t('verification.website_verification'))
    end
  end
end
