# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings Profiles' do
  describe 'GET /settings' do
    it 'redirects to the Rails verification page' do
      get settings_path

      expect(response)
        .to redirect_to(settings_verification_path)
    end
  end

  describe 'GET /settings/profile' do
    before { sign_in Fabricate(:user) }

    it 'redirects to the web app profile editor' do
      get settings_profile_path

      expect(response)
        .to redirect_to(edit_profile_path)
    end
  end
end
