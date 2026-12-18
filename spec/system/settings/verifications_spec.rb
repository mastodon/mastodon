# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings verification page' do
  let(:user) { Fabricate :user }

  before { sign_in user }

  describe 'Viewing the verification page' do
    it 'shows verification instructions' do
      visit settings_verification_path

      expect(page)
        .to have_text(verification_summary)
        .and have_private_cache_control
    end
  end

  def verification_summary
    I18n.t('verification.website_verification')
  end
end
