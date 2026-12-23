# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RelayPreference do
  describe 'Associations' do
    specify(:aggregate_failures) do
      expect(subject).to belong_to(:account).required
      expect(subject).to belong_to(:relay).required
    end
  end
end
