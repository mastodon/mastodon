# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings Featured Tags' do
  describe 'GET /settings/featured_tags' do
    before { sign_in Fabricate(:user) }

    it 'redirects to the web app profile editor' do
      get settings_featured_tags_path

      expect(response)
        .to redirect_to(edit_profile_path)
    end
  end
end
