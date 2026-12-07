# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Editing a profile', :js, :streaming do
  include ProfileStories

  let(:finished_onboarding) { true }
  let(:display_name) { 'Bob Example' }
  let(:bio) { 'Writing about dogs and cats.' }
  let(:field_name) { 'My favorite things' }
  let(:field_value) { 'Reading books, writing on napkins, and exploring the countryside.' }

  before do
    as_a_logged_in_user
    visit '/profile/edit'
  end

  it 'saves changes to the display name and bio' do
    update_display_name
    update_bio

    expect(bob.account.reload)
      .to have_attributes(display_name: display_name, note: bio)

    visit '/profile/edit'

    expect(page)
      .to have_text(display_name)
      .and have_text(bio)
  end

  it 'adds and edits a custom field despite recommended length warnings' do
    add_custom_field

    click_on frontend_translations('account_edit.field_actions.edit')

    within('[role="dialog"]') do
      fill_in frontend_translations('account_edit.field_edit_modal.name_label'), with: field_name
      fill_in frontend_translations('account_edit.field_edit_modal.value_label'), with: field_value
      find_field(frontend_translations('account_edit.field_edit_modal.value_label')).send_keys(:tab)

      expect(page)
        .to have_text(frontend_translations('account_edit.field_edit_modal.length_warning'))

      click_on frontend_translations('account_edit.save')
    end

    expect(page)
      .to have_no_css('[role="dialog"]')
    expect(bob.account.reload.fields)
      .to contain_exactly(have_attributes(name: field_name, value: field_value))

    visit '/profile/edit'

    expect(page)
      .to have_text(field_name)
      .and have_text(field_value)
  end

  def update_display_name
    click_on frontend_translations('account_edit.display_name.add_label')

    within('[role="dialog"]') do
      fill_in with: display_name
      click_on frontend_translations('account_edit.save')
    end

    expect(page)
      .to have_no_css('[role="dialog"]')
      .and have_text(display_name)
  end

  def update_bio
    click_on frontend_translations('account_edit.bio.add_label')

    within('[role="dialog"]') do
      fill_in with: bio
      click_on frontend_translations('account_edit.save')
    end

    expect(page)
      .to have_no_css('[role="dialog"]')
      .and have_text(bio)
  end

  def add_custom_field
    click_on frontend_translations('account_edit.custom_fields.add_label')

    within('[role="dialog"]') do
      fill_in frontend_translations('account_edit.field_edit_modal.name_label'), with: 'Hobbies'
      fill_in frontend_translations('account_edit.field_edit_modal.value_label'), with: 'Reading'
      click_on frontend_translations('account_edit.save')
    end

    expect(page)
      .to have_no_css('[role="dialog"]')
      .and have_text('Hobbies')
      .and have_text('Reading')
  end
end
