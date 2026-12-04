# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ActivityPub::InlineSigning do
  let(:account) { Fabricate(:account, keypairs: []) }

  let(:json) do
    {
      '@context': [
        'https://www.w3.org/ns/activitystreams',
      ],
      type: 'Create',
      actor: ActivityPub::TagManager.instance.uri_for(account),
      object: {
        type: 'Note',
        content: 'hello world',
      },
    }.deep_stringify_keys
  end

  before do
    account.keypairs.destroy_all

    Fabricate(:keypair, account: account, type: :rsa, public_key: SigningKeysHelpers::PUBLIC_RSA_TEST_KEY, private_key: SigningKeysHelpers::PRIVATE_RSA_TEST_KEY)
    Fabricate(:keypair, account: account, type: :ed25519, public_key: SigningKeysHelpers::PUBLIC_ED25519_TEST_KEY, private_key: SigningKeysHelpers::PRIVATE_ED25519_TEST_KEY)
    Fabricate(:keypair, account: account, type: :'ml-dsa-44', public_key: SigningKeysHelpers::PUBLIC_MLDSA44_TEST_KEY, private_key: SigningKeysHelpers::PRIVATE_MLDSA44_TEST_KEY)

    account.reload

    # Verification requires fetching the key, which we don't support for local keys
    account.keypairs.each do |keypair|
      allow(Keypair).to receive(:from_keyid).with(keypair.full_uri).and_return(keypair)
    end
  end

  describe '#sign!' do
    subject { described_class.sign!(json, account) }

    context 'when not given a specific key and all algorithms are allowed' do
      before do
        Rails.configuration.x.federation.inline_signing[:usable_algorithms] = %w(rsa ed25519 ml-dsa-44)
      end

      it 'is verifiable both with linked-data signatures and object integrity proofs' do
        expect(ActivityPub::ObjectIntegrityProof.new(subject.without('signature')).verify_actor!).to eq account
        expect(ActivityPub::LinkedDataSignature.new(subject).verify_actor!).to eq account
      end
    end

    context 'when not given a specific key and only RSA is allowed' do
      before do
        Rails.configuration.x.federation.inline_signing[:usable_algorithms] = %w(rsa)
      end

      it 'is verifiable only with Linked-Data Signatures' do
        expect(ActivityPub::ObjectIntegrityProof.new(subject.without('signature')).verify_actor!).to be_nil
        expect(ActivityPub::LinkedDataSignature.new(subject).verify_actor!).to eq account
      end
    end

    context 'when not given a specific key and only ed25519 is allowed' do
      before do
        Rails.configuration.x.federation.inline_signing[:usable_algorithms] = %w(ed25519)
      end

      it 'is verifiable only with FEP-8b32' do
        expect(ActivityPub::ObjectIntegrityProof.new(subject.without('signature')).verify_actor!).to eq account
        expect(ActivityPub::LinkedDataSignature.new(subject).verify_actor!).to be_nil
      end
    end
  end
end
