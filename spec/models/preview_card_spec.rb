# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PreviewCard do
  describe 'Scopes' do
    describe '.without_pinned_statuses' do
      let!(:unpinned_card) { Fabricate(:preview_card) }
      let!(:pinned_card) { Fabricate(:preview_card) }

      before do
        unpinned_card.statuses << Fabricate(:status)
        pinned_card.statuses << Fabricate(:status_pin).status
      end

      it 'includes only cards with no pinned statuses' do
        expect(described_class.without_pinned_statuses)
          .to contain_exactly(unpinned_card)
      end
    end
  end

  describe 'Validations' do
    describe 'url' do
      it { is_expected.to allow_values('http://example.host/path', 'https://example.host/path').for(:url) }
      it { is_expected.to_not allow_value('javascript:alert()').for(:url) }
    end
  end
end
