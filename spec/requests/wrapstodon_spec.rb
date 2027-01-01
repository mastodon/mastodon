# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Wrapstodon' do
  include RoutingHelper

  let(:generated_annual_report) { AnnualReport.new(user.account, year).generate }
  let(:user) { Fabricate :user }
  let(:year) { Time.current.year }

  describe 'GET /@:account_username/wrapstodon/:year/:share_key' do
    shared_examples 'a report with a preview image' do |preview_year|
      it 'renders successfully with the expected preview image' do
        get public_wrapstodon_path(account_username: user.account.username, year: generated_annual_report.year, share_key: generated_annual_report.share_key)

        expect(response)
          .to have_http_status(200)
        expect(response.parsed_body.at_css('meta[property="og:image"]')['content'])
          .to eq(frontend_asset_url("images/archetypes/previews/#{preview_year}/lurker.jpg"))
      end
    end

    context 'when the report is for 2025' do
      let(:year) { 2025 }

      it_behaves_like 'a report with a preview image', 2025
    end

    context 'when the report is for 2026' do
      let(:year) { 2026 }

      it_behaves_like 'a report with a preview image', 2026
    end

    context 'when the report is newer than the available previews' do
      let(:year) { 2027 }

      it_behaves_like 'a report with a preview image', 2026
    end

    context 'when share_key is invalid' do
      it 'returns not found' do
        get public_wrapstodon_path(account_username: user.account.username, year: generated_annual_report.year, share_key: 'sharks')

        expect(response)
          .to have_http_status(404)
      end
    end
  end
end
