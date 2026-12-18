# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Web app routes' do
  describe '#edit_profile_path' do
    it 'generates the react profile editor path' do
      expect(edit_profile_path)
        .to eq('/profile/edit')
    end

    it 'uses the existing web app route' do
      expect(get(edit_profile_path))
        .to route_to('home#index', any: 'edit')
    end
  end
end
