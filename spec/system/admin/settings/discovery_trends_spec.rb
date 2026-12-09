# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin trend settings' do
  let(:admin_user) { Fabricate(:admin_user) }

  before { sign_in(admin_user) }

  it 'renders and saves the configurable trend fields' do
    visit admin_settings_discovery_path

    expect(page)
      .to have_field(form_label('form_admin_settings.trends_statuses_threshold'), with: '5')
    expect(page)
      .to have_field(form_label('form_admin_settings.trends_statuses_score_halflife_hours'), with: '1')
    expect(page)
      .to have_field(form_label('form_admin_settings.trends_tags_threshold'), with: '5')
    expect(page)
      .to have_field(form_label('form_admin_settings.trends_links_threshold'), with: '5')
    fill_in form_label('form_admin_settings.trends_statuses_threshold'), with: '2'
    fill_in form_label('form_admin_settings.trends_statuses_score_halflife_hours'), with: '3'
    fill_in form_label('form_admin_settings.trends_tags_threshold'), with: '4'
    fill_in form_label('form_admin_settings.trends_links_threshold'), with: '6'

    click_on submit_button

    expect(page)
      .to have_content(success_message)
    expect(Setting)
      .to have_attributes(
        trends_statuses_threshold: 2,
        trends_statuses_score_halflife_hours: 3,
        trends_tags_threshold: 4,
        trends_links_threshold: 6
      )
  end
end
