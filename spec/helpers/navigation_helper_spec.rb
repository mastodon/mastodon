# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NavigationHelper do
  describe '#navigation_label' do
    it 'combines the icon and translated label as safe HTML' do
      expect(helper.navigation_label('person', helper.t('settings.profile')))
        .to eq(helper.safe_join([helper.material_symbol('person'), helper.t('settings.profile')]))
        .and be_html_safe
    end

    it 'preserves the literal Sidekiq label' do
      expect(helper.navigation_label('diamond', 'Sidekiq'))
        .to eq(helper.safe_join([helper.material_symbol('diamond'), 'Sidekiq']))
    end

    it 'escapes HTML in the label while preserving the icon' do
      expect(helper.navigation_label('person', '<script>alert("test")</script>'))
        .to include(helper.material_symbol('person'))
        .and include('&lt;script&gt;')
        .and be_html_safe
    end
  end
end
