# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Manifest' do
  describe 'GET /manifest' do
    before { get '/manifest' }

    it 'returns http success with manifest data and no theme or background colors' do
      expect(response)
        .to have_http_status(200)
        .and have_cacheable_headers
        .and have_attributes(
          content_type: match('application/json')
        )
      expect(response.parsed_body)
        .to include(
          id: '/home',
          name: 'Mastodon'
        )

      expect(response.parsed_body)
        .to_not include(:theme_color, :background_color)
    end
  end
end
