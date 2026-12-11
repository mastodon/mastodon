# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'application/_account_link.html.haml' do
  before { view.extend view_helpers }

  context 'with a missing account' do
    it 'renders the missing contact message without a link' do
      render 'application/account_link', account: nil

      expect(rendered)
        .to include(I18n.t('about.contact_missing'), I18n.t('about.contact_unavailable'))
        .and have_no_link
    end
  end

  context 'with an account' do
    let(:account) { Fabricate.build(:account, display_name: 'Alice') }

    it 'renders the display name and a link to the account' do
      render 'application/account_link', account: account

      expect(rendered)
        .to have_link("Alice @#{account.acct}", href: web_url("@#{account.pretty_acct}"))
    end

    it 'uses an explicit path when provided' do
      render 'application/account_link', account: account, path: '/custom-path'

      expect(rendered)
        .to have_link("Alice @#{account.acct}", href: '/custom-path')
    end
  end

  def view_helpers
    Module.new do
      def current_account = nil
    end
  end
end
