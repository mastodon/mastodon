# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RSS::Builder do
  subject { described_class.new }

  describe '#to_xml' do
    context 'when an item contains invalid XML characters' do
      before do
        subject.dsl.item do |item|
          item.description("raise them communally \u0001a la Plato’s Republic")
        end
      end

      it 'removes invalid characters while preserving the remaining text' do
        expect(Nokogiri::XML(subject.to_xml).at_xpath('/rss/channel/item/description').text)
          .to eq('raise them communally a la Plato’s Republic')
      end
    end
  end
end
