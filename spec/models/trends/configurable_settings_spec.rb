# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Configurable trend settings' do
  describe Trends::Statuses do
    subject(:trends) { described_class.new }

    it 'reads current settings without recreating the trends object' do
      allow(Setting).to receive_messages(
        trends_statuses_threshold: 2,
        trends_statuses_score_halflife_hours: 3
      )

      expect(trends.send(:effective_threshold)).to eq(2)
      expect(trends.send(:effective_score_halflife)).to eq(3.hours)
    end

    it 'preserves explicitly supplied options' do
      trends = described_class.new(threshold: 7, score_halflife: 8.hours)

      allow(Setting).to receive_messages(
        trends_statuses_threshold: 2,
        trends_statuses_score_halflife_hours: 3
      )

      expect(trends.send(:effective_threshold)).to eq(7)
      expect(trends.send(:effective_score_halflife)).to eq(8.hours)
    end

    it 'falls back to upstream options for invalid settings' do
      allow(Setting).to receive_messages(
        trends_statuses_threshold: 'invalid',
        trends_statuses_score_halflife_hours: nil
      )

      expect(trends.send(:effective_threshold)).to eq(5)
      expect(trends.send(:effective_score_halflife)).to eq(1.hour)
    end
  end

  describe Trends::Tags do
    subject(:trends) { described_class.new }

    it 'reads the current threshold setting' do
      allow(Setting).to receive(:trends_tags_threshold).and_return(2)

      expect(trends.send(:effective_threshold)).to eq(2)
    end

    it 'preserves an explicitly supplied threshold' do
      trends = described_class.new(threshold: 7)
      allow(Setting).to receive(:trends_tags_threshold).and_return(2)

      expect(trends.send(:effective_threshold)).to eq(7)
    end

    it 'falls back to the upstream threshold for an invalid setting' do
      allow(Setting).to receive(:trends_tags_threshold).and_return('invalid')

      expect(trends.send(:effective_threshold)).to eq(5)
    end
  end

  describe Trends::Links do
    subject(:trends) { described_class.new }

    it 'reads the current threshold setting' do
      allow(Setting).to receive(:trends_links_threshold).and_return(2)

      expect(trends.send(:effective_threshold)).to eq(2)
    end

    it 'preserves an explicitly supplied threshold' do
      trends = described_class.new(threshold: 7)
      allow(Setting).to receive(:trends_links_threshold).and_return(2)

      expect(trends.send(:effective_threshold)).to eq(7)
    end

    it 'falls back to the upstream threshold for an invalid setting' do
      allow(Setting).to receive(:trends_links_threshold).and_return(nil)

      expect(trends.send(:effective_threshold)).to eq(5)
    end
  end
end
