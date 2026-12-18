# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PreviewCard do
  describe 'Validations' do
    describe 'url' do
      specify(:aggregate_failures) do
        expect(subject).to allow_values('http://example.host/path', 'https://example.host/path').for(:url)
        expect(subject).to_not allow_value('javascript:alert()').for(:url)
      end
    end
  end
end
