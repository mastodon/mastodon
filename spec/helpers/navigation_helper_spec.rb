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

  describe '#navigation_self_destruct?' do
    subject { helper.navigation_self_destruct? }

    context 'with self-destruct enabled' do
      before { allow(SelfDestructHelper).to receive(:self_destruct?).and_return(true) }

      it { is_expected.to be true }
    end

    context 'with self-destruct disabled' do
      before { allow(SelfDestructHelper).to receive(:self_destruct?).and_return(false) }

      it { is_expected.to be false }
    end
  end

  describe '#settings_navigation_available?' do
    subject { helper.settings_navigation_available? }

    let(:user) { instance_double(User, functional?: true) }

    before do
      helper.extend(Module.new { attr_accessor :current_user })
      helper.current_user = user
    end

    context 'with self-destruct disabled' do
      before { allow(SelfDestructHelper).to receive(:self_destruct?).and_return(false) }

      context 'with a functional user' do
        it { is_expected.to be true }
      end

      context 'without a functional user' do
        before { allow(user).to receive(:functional?).and_return(false) }

        it { is_expected.to be false }
      end
    end

    context 'with self-destruct enabled' do
      before { allow(SelfDestructHelper).to receive(:self_destruct?).and_return(true) }

      context 'with a functional user' do
        it { is_expected.to be false }
      end

      context 'without a functional user' do
        before { allow(user).to receive(:functional?).and_return(false) }

        it { is_expected.to be false }
      end
    end
  end
end
