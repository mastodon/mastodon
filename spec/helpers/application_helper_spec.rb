# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationHelper do
  describe 'html_classes' do
    context 'with non-default user settings' do
      let(:user) { Fabricate :user }

      before do
        user.settings['web.use_system_font'] = true
        user.settings['web.reduce_motion'] = true
        user.save!

        helper.extend controller_helpers(user.account)
      end

      it 'uses the current theme and user settings classes in the result' do
        expect(helper.html_classes)
          .to include('system-font')
          .and include('reduce-motion')
      end

      private

      def controller_helpers(account)
        Module.new do
          define_method(:current_account) { account }
        end
      end
    end
  end

  describe 'body_classes' do
    context 'with a body class string from a controller' do
      it 'includes values set via content_for' do
        helper.content_for(:body_classes) { 'admin' }

        expect(helper.body_classes)
          .to include('admin')
      end
    end
  end

  describe 'locale_direction' do
    it 'adds rtl body class if locale is Arabic' do
      I18n.with_locale(:ar) do
        expect(helper.locale_direction).to eq 'rtl'
      end
    end

    it 'adds rtl body class if locale is Farsi' do
      I18n.with_locale(:fa) do
        expect(helper.locale_direction).to eq 'rtl'
      end
    end

    it 'adds rtl if locale is Hebrew' do
      I18n.with_locale(:he) do
        expect(helper.locale_direction).to eq 'rtl'
      end
    end

    it 'does not add rtl if locale is Thai' do
      I18n.with_locale(:th) do
        expect(helper.locale_direction).to_not eq 'rtl'
      end
    end
  end

  describe '#material_symbol' do
    it 'returns an svg with the icon and options' do
      expect(helper.material_symbol('lock', class: :test, data: { hidden: true }))
        .to match('<svg.*/svg>')
        .and match('class="icon material-lock test"')
        .and match('data-hidden="true"')
    end
  end

  describe '#phosphor_icon' do
    it 'returns an svg with the icon and options' do
      result = helper.phosphor_icon('arrows-clockwise', class: :test, data: { hidden: true })
      svg = Nokogiri::HTML5.fragment(result).at_css('svg')

      expect(svg.classes)
        .to contain_exactly('icon', 'phosphor-arrows-clockwise', 'test')
      expect(svg['data-hidden']).to eq('true')
      expect(svg['aria-hidden']).to eq('true')
    end

    it 'appends whitespace by default' do
      expect(helper.phosphor_icon('arrows-clockwise'))
        .to end_with('</svg> ')
    end

    it 'can omit trailing whitespace' do
      expect(helper.phosphor_icon('arrows-clockwise', whitespace: false))
        .to end_with('</svg>')
    end
  end

  describe 'open_registrations?' do
    it 'returns true when open for registrations' do
      allow(Setting).to receive(:[]).with('registrations_mode').and_return('open')

      expect(helper.open_registrations?).to be true
      expect(Setting).to have_received(:[]).with('registrations_mode')
    end

    it 'returns false when closed for registrations' do
      allow(Setting).to receive(:[]).with('registrations_mode').and_return('none')

      expect(helper.open_registrations?).to be false
      expect(Setting).to have_received(:[]).with('registrations_mode')
    end
  end

  describe 'available_sign_up_url' do
    context 'when registrations are closed' do
      before do
        allow(Setting).to receive(:[]).with('registrations_mode').and_return 'none'
      end

      it 'redirects to joinmastodon site' do
        expect(helper.available_sign_up_url).to match(/joinmastodon.org/)
      end
    end

    context 'when in omniauth only mode' do
      around do |example|
        ClimateControl.modify OMNIAUTH_ONLY: 'true' do
          example.run
        end
      end

      it 'redirects to joinmastodon site' do
        expect(helper.available_sign_up_url).to match(/joinmastodon.org/)
      end
    end

    context 'when registrations are allowed' do
      it 'returns a link to the registration page' do
        expect(helper.available_sign_up_url).to eq(new_user_registration_url)
      end
    end
  end

  describe 'omniauth_only?' do
    context 'when env var is set to true' do
      around do |example|
        ClimateControl.modify OMNIAUTH_ONLY: 'true' do
          example.run
        end
      end

      it 'returns true' do
        expect(helper).to be_omniauth_only
      end
    end

    context 'when env var is not set' do
      around do |example|
        ClimateControl.modify OMNIAUTH_ONLY: nil do
          example.run
        end
      end

      it 'returns false' do
        expect(helper).to_not be_omniauth_only
      end
    end
  end

  describe 'quote_wrap' do
    it 'indents and quote wraps text' do
      text = <<~TEXT
        Hello this is a nice message for you to quote.
        Be careful because it has two lines.
      TEXT

      expect(helper.quote_wrap(text)).to eq <<~EXPECTED.strip
        > Hello this is a nice message for you to quote.
        > Be careful because it has two lines.
      EXPECTED
    end
  end

  describe 'storage_host' do
    context 'when S3 alias is present' do
      around do |example|
        ClimateControl.modify S3_ALIAS_HOST: 's3.alias' do
          example.run
        end
      end

      it 'returns true' do
        expect(helper.storage_host).to eq('https://s3.alias')
      end
    end

    context 'when S3 alias includes a path component' do
      around do |example|
        ClimateControl.modify S3_ALIAS_HOST: 's3.alias/path' do
          example.run
        end
      end

      it 'returns a correct URL' do
        expect(helper.storage_host).to eq('https://s3.alias/path')
      end
    end

    context 'when S3 cloudfront is present' do
      around do |example|
        ClimateControl.modify S3_CLOUDFRONT_HOST: 's3.cloudfront' do
          example.run
        end
      end

      it 'returns true' do
        expect(helper.storage_host).to eq('https://s3.cloudfront')
      end
    end
  end

  describe 'storage_host?' do
    context 'when S3 alias is present' do
      around do |example|
        ClimateControl.modify S3_ALIAS_HOST: 's3.alias' do
          example.run
        end
      end

      it 'returns true' do
        expect(helper.storage_host?).to be true
      end
    end

    context 'when S3 cloudfront is present' do
      around do |example|
        ClimateControl.modify S3_CLOUDFRONT_HOST: 's3.cloudfront' do
          example.run
        end
      end

      it 'returns true' do
        expect(helper.storage_host?).to be true
      end
    end

    context 'when neither env value is present' do
      it 'returns false' do
        expect(helper.storage_host?).to be false
      end
    end
  end

  describe 'title' do
    it 'returns site title on production environment' do
      Setting.site_title = 'site title'
      allow(Rails.env).to receive(:production?).and_return(true)
      expect(helper.title).to eq 'site title'
      expect(Rails.env).to have_received(:production?)
    end

    it 'returns site title with note on non-production environment' do
      Setting.site_title = 'site title'
      allow(Rails.env).to receive(:production?).and_return(false)
      expect(helper.title).to eq 'site title (Dev)'
      expect(Rails.env).to have_received(:production?)
    end
  end

  describe 'html_title' do
    before do
      allow(Rails.env).to receive(:production?).and_return(true)
    end

    context 'with a page_title content_for value' do
      it 'uses the value in the html title' do
        Setting.site_title = 'Site Title'
        helper.content_for(:page_title, 'Test Value')

        expect(helper.html_title).to eq 'Test Value - Site Title'
        expect(helper.html_title).to be_html_safe
      end

      it 'does not escape twice' do
        Setting.site_title = 'Site Title'
        helper.content_for(:page_title, '&quot;Test Value&quot;'.html_safe)

        expect(helper.html_title).to eq '&quot;Test Value&quot; - Site Title'
        expect(helper.html_title).to be_html_safe
      end
    end

    context 'without any page_title content_for value' do
      it 'returns the site title' do
        Setting.site_title = 'Site Title'

        expect(helper.html_title).to eq 'Site Title'
        expect(helper.html_title).to be_html_safe
      end
    end
  end

  describe '#render_initial_state' do
    subject(:initial_state) { JSON.parse(Nokogiri::HTML.fragment(helper.render_initial_state).at_css('script#initial-state').text) }

    let!(:contact_account) { Fabricate(:account, username: 'contact') }

    before do
      Fabricate(:account, username: 'first')
      helper.define_singleton_method(:current_account) { nil }
      helper.define_singleton_method(:user_signed_in?) { false }
    end

    context 'when in single user mode' do
      before do
        helper.define_singleton_method(:single_user_mode?) { true }
        allow(Rails.configuration.x).to receive(:single_user_mode).and_return(true)
      end

      it 'sets the owner to the configured site contact' do
        Setting.site_contact_username = 'contact'

        expect(initial_state.dig('meta', 'owner')).to eq contact_account.id.to_s
      end

      it 'handles a site contact with a leading at sign and whitespace' do
        Setting.site_contact_username = ' @contact '

        expect(initial_state.dig('meta', 'owner')).to eq contact_account.id.to_s
      end

      it 'does not set an owner when the site contact is not a local account' do
        Setting.site_contact_username = 'missing'

        expect(initial_state.dig('meta', 'owner')).to be_nil
      end
    end

    context 'when not in single user mode' do
      before do
        helper.define_singleton_method(:single_user_mode?) { false }
        Setting.site_contact_username = 'contact'
      end

      it 'does not set an owner' do
        expect(initial_state.dig('meta', 'owner')).to be_nil
      end
    end
  end
end
