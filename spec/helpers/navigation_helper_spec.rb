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

  describe '#software_updates_navigation_label' do
    subject { helper.software_updates_navigation_label }

    context 'with an urgent update pending' do
      before { allow(SoftwareUpdate).to receive(:urgent_pending?).and_return(true) }

      it { is_expected.to eq(helper.navigation_label('report', helper.t('admin.critical_update_pending'))) }
    end

    context 'without an urgent update pending' do
      before { allow(SoftwareUpdate).to receive(:urgent_pending?).and_return(false) }

      it { is_expected.to eq(helper.navigation_label('system_update_alt', helper.t('admin.update_available'))) }
    end
  end

  describe '#software_updates_navigation_class' do
    subject { helper.software_updates_navigation_class }

    before do
      allow(SoftwareUpdate).to receive(:urgent_pending?).and_return(false)
      allow(SoftwareDeprecation).to receive(:current).and_return(nil)
    end

    context 'with an urgent update pending' do
      before { allow(SoftwareUpdate).to receive(:urgent_pending?).and_return(true) }

      it { is_expected.to eq('warning') }
    end

    context 'with an unsupported version' do
      before { allow(SoftwareDeprecation).to receive(:current).and_return(instance_double(SoftwareDeprecation, unsupported?: true)) }

      it { is_expected.to eq('warning') }
    end

    context 'with a supported version' do
      before { allow(SoftwareDeprecation).to receive(:current).and_return(instance_double(SoftwareDeprecation, unsupported?: false)) }

      it { is_expected.to be_nil }
    end

    context 'without a deprecation record' do
      it { is_expected.to be_nil }
    end
  end

  describe '#software_updates_navigation_visible?' do
    subject { helper.software_updates_navigation_visible? }

    let(:user) { instance_double(User) }

    before do
      allow(helper).to receive(:current_user).and_return(user)
      allow(user).to receive(:can?).with(:view_devops).and_return(true)
      allow(SoftwareUpdate).to receive_messages(check_enabled?: true, pending?: true)
    end

    context 'with update checks enabled, permission, and a pending update' do
      it { is_expected.to be true }
    end

    context 'with update checks disabled' do
      before { allow(SoftwareUpdate).to receive(:check_enabled?).and_return(false) }

      it { is_expected.to be false }
    end

    context 'without permission to view devops' do
      before { allow(user).to receive(:can?).with(:view_devops).and_return(false) }

      it { is_expected.to be false }
    end

    context 'without a pending update' do
      before { allow(SoftwareUpdate).to receive(:pending?).and_return(false) }

      it { is_expected.to be false }
    end
  end
end
