# frozen_string_literal: true

require 'rails_helper'

RSpec.describe WebauthnCredential do
  describe 'Validations' do
    subject { Fabricate.build :webauthn_credential }

    it { is_expected.to validate_presence_of(:external_id, :nickname, :public_key, :sign_count) }

    specify(:aggregate_failures) do
      expect(subject).to validate_uniqueness_of(:external_id)
      expect(subject).to validate_uniqueness_of(:nickname).scoped_to(:user_id)
      expect(subject).to validate_numericality_of(:sign_count).only_integer.is_greater_than_or_equal_to(0).is_less_than(described_class::SIGN_COUNT_LIMIT)
    end
  end
end
