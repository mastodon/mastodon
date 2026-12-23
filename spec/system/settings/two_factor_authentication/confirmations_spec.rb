# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings 2FA Confirmations' do
  let(:user) { Fabricate(:user, otp_secret: otp_secret) }
  let(:new_otp_secret) { find('.qr-alternative__code').text.delete(' ') }
  let(:backup_code) { +'147e7284c95bd260b91ed17820860019' }

  before do
    freeze_time
    sign_in user
  end

  shared_examples 'setting up an authenticator app' do
    it 'displays the QR code and confirms the secret with recovery codes', :inline_jobs do
      visit settings_otp_authentication_path
      click_on I18n.t('otp_authentication.setup')

      fill_in 'form_challenge_current_password', with: user.password
      click_on I18n.t('challenge.confirm')

      expect(page)
        .to have_title(I18n.t('settings.two_factor_authentication'))
        .and have_field(I18n.t('simple_form.labels.defaults.otp_attempt'))
      expect(page.html)
        .to include(qr_code_markup)

      fill_in I18n.t('simple_form.labels.defaults.otp_attempt'), with: ROTP::TOTP.new(new_otp_secret).now
      allow(SecureRandom).to receive(:hex).and_return(backup_code)

      expect { click_on I18n.t('otp_authentication.enable') }
        .to change { user.reload.otp_secret }.to(new_otp_secret)
        .and change { user.reload.otp_required_for_login }.from(false).to(true)
        .and change { user.reload.otp_backup_codes }.from(nil).to(be_present)
        .and send_email(to: user.email, subject: I18n.t('devise.mailer.two_factor_enabled.subject'))

      expect(page)
        .to have_title(I18n.t('settings.two_factor_authentication'))
        .and have_text(I18n.t('two_factor_authentication.enabled_success'))
        .and have_css('ol.recovery-codes li', count: 10, text: backup_code)
    end
  end

  context 'without an existing OTP secret' do
    let(:otp_secret) { nil }

    it_behaves_like 'setting up an authenticator app'
  end

  context 'with an existing OTP secret' do
    let(:otp_secret) { User.generate_otp_secret }

    it_behaves_like 'setting up an authenticator app'
  end

  def qr_code_markup
    RQRCode::QRCode
      .new(ROTP::TOTP.new(new_otp_secret, issuer: Rails.configuration.x.local_domain).provisioning_uri(user.email))
      .as_svg(padding: 0, module_size: 4, use_path: true)
  end
end
