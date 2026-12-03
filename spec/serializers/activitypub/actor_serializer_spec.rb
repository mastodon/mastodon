# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ActivityPub::ActorSerializer do
  subject { serialized_record_json(record, described_class, adapter: ActivityPub::Adapter) }

  describe '#type' do
    context 'with the instance actor' do
      let(:record) { Account.find(Account::INSTANCE_ACTOR_ID) }

      it { is_expected.to include('type' => 'Application') }
    end

    context 'with an application actor' do
      let(:record) { Fabricate :account, actor_type: 'Application' }

      it { is_expected.to include('type' => 'Service') }
    end

    context 'with a service actor' do
      let(:record) { Fabricate :account, actor_type: 'Service' }

      it { is_expected.to include('type' => 'Service') }
    end

    context 'with a Group actor' do
      let(:record) { Fabricate :account, actor_type: 'Group' }

      it { is_expected.to include('type' => 'Group') }
    end

    context 'with a Person actor' do
      let(:record) { Fabricate :account, actor_type: 'Person' }

      it { is_expected.to include('type' => 'Person') }
    end
  end

  describe '#publicKey' do
    let(:record) { Fabricate(:account) }

    it "includes the actor's RSA public key" do
      keypair = record.keypair(type: :rsa)

      expect(subject)
        .to include(
          'publicKey' => {
            'id' => keypair.full_uri,
            'owner' => ActivityPub::TagManager.instance.uri_for(record),
            'publicKeyPem' => keypair.keypair.public_to_pem,
          }
        )
    end
  end

  describe '#assertionMethod' do
    let(:record) { Fabricate(:account, keypairs: []) }

    context 'when the actor has no Ed25519 or ML-DSA-44 keypair' do
      before do
        record.keypairs.delete_all
        Fabricate(:keypair, account: record, type: :rsa)

        record.keypairs.reload
      end

      it 'does not include FEP-521a definitions' do
        expect(subject)
          .to_not include('assertionMethod')
        expect(subject['@context'])
          .to_not include('https://www.w3.org/ns/cid/v1')
      end
    end

    context 'when the actor has an Ed25519 and a ML-DSA-44 keypair' do
      let(:rsa_keypair) { Fabricate(:keypair, account: record, type: :rsa) }
      let(:ed25519_keypair) { Fabricate(:keypair, account: record, public_key: SigningKeysHelpers::PUBLIC_ED25519_TEST_KEY, private_key: SigningKeysHelpers::PRIVATE_ED25519_TEST_KEY, type: :ed25519) }
      let(:mldsa_keypair) { Fabricate(:keypair, account: record, public_key: SigningKeysHelpers::PUBLIC_MLDSA44_TEST_KEY, private_key: SigningKeysHelpers::PRIVATE_MLDSA44_TEST_KEY, type: :'ml-dsa-44') }

      before do
        record.keypairs.delete_all

        rsa_keypair
        ed25519_keypair
        mldsa_keypair

        record.keypairs.reload
      end

      it 'includes the FEP-521a representation of all keys' do
        expect(subject)
          .to include(
            'assertionMethod' => contain_exactly(
              a_hash_including(
                'id' => rsa_keypair.full_uri,
                'type' => 'Multikey',
                'controller' => ActivityPub::TagManager.instance.uri_for(record),
                'publicKeyMultibase' => 'z2MGw4gk84USotaWf4AkJ83DcnrfgGaceF86KQXRYMfQ7xqnUFkcS58wUVqQeJMf9V5Kimhk5EQ46yYE3mBhkA1BwVi6MWFx8xexzXnB76kgLgTzHKFuUjyiFpuy1JENFDyPE4SuiHwSfqTjBAytt12ttfTNuqBYofY9kXT8Uz2mVWw7jX6PHsNkPRdWmQQtXsCZ4q6khdRvEMVY5XENWVeBDhKDfoiZaKxghniT9sPoBvp3iWcHB4tv2mS8KApXQFQCy4ZBv4j8SkRZAhos5b5EWZQRcndqzYqBCkjXvTQuoZfdfwKzMduiSb4XJ4Ej1f6ZwySawN6V9yGkmQtfeTP9M1LNWEUiTEr7V3YnBmtq8UoDHy6k6D5AageBATqHEnFS99BdsPYhWBxJKGdrRW' # rubocop:disable Layout/LineLength
              ),
              a_hash_including(
                'id' => ed25519_keypair.full_uri,
                'type' => 'Multikey',
                'controller' => ActivityPub::TagManager.instance.uri_for(record),
                'publicKeyMultibase' => 'z6MkspeyWmcHaXMbW7kxu9T743HWtn7ziNq94VhEnVrQ4edH'
              ),
              a_hash_including(
                'id' => mldsa_keypair.full_uri,
                'type' => 'Multikey',
                'controller' => ActivityPub::TagManager.instance.uri_for(record),
                'publicKeyMultibase' => 'z4sdagPEdvM63rTTQD7SFY4jGpPRC4kr5Aeyo6xh2Qt2Xmcq2etnHi1ubcdiYXYtUMWF1k5rgiYjjBnyLASqxhRQSpo26uHRPNzbPipSi1RVGvngvHfLcLffEPB7Et1w8yRjTKSJ73NHieagfX8NakyMdRmTZCJ9Zm2Bz1BQ9gZEkLxyzHWC2Z2yRZKL49UeUeiCRyFzZePQQCcMdBMkJrS5R6WjgDFDHrGGWxy9gbN8xoUaX2H4ziyYP58KTkYkB5YYbmcWV4N8sKGhQYRqamtF3ruH82yUm4iZNUur6mtMzPaGoZ4vMpDodN8yKfov3An7JDFyKppavZcTC6z29HMpQ5nGTZns35wvYpXukBpkbuUB2LqVc7QS8BySB8mRXTjeibtRxg8rTkcAq7rCC3LPypP1Z5NzoLJ9MNQsPyGUZzNPwh9hqQ2S1bCSVtxTzVxKjzhEYb4TdvCaH9NNjUiQGYmBC75yzG2wYsgeYZt4VGkYCoooUuHB7HkJwDVtyNa1GdvGePJSGEHoqmZaGAtjPDYFUK5XCifsQpa2me2k2Bbd2GReajAbWfeSx3sNTNS91qxAonrdndLQcjvKU4UKog5dF9LDe3jaKbWehY9UsqTeUCuqZQM8NLfHngecxGhps2Dgp8JdipQ2FLHmB2Dxqs6uCLajWxM8NpKtXHVaWcviBUYdSwbBXiHpEzHMh1jscBw12SQ3Hi2VrEX4PkBu3vm8jFgf5TFSUmYRUbEAeS3NKtcvKrNriUAZnivwzc458rGZ7nbarUoC9fh2ddR5RFojXyXdQyzo1oLpXkd441XfAyrgybNiAUP1FMX4GVeitPMYDdNuKmPP7xrsSr8SnFrrEXLFjkDEM8ZNA5jgceS6Mei8mRDN9oq9MeNNv8ihTBZmhvcKHJGxwBbwSxzTqs6A8oeYuPxoTNTdPyHqkaLGKypBWijgow5WX3XnYDE9vBTaE1f1sjsjZnAGY7RAdYY6XesWUMn8Wz7Gs6WVJwxakWMVZXxNLiZFjSzWX6L2WuwUJKU2qXHn6j98hxu9LgFvU2zPu6VDQ2aDTFqWjjreg7b5QpUYQzB9EPusnk4r7RoWpwDPBSmam7XuwrLfKAtRCZL1ay5snALw77W2mWtQE5DocF2hxyEJBMdyKrCQYHhRG7qGDyGjgFT4NDzmm2Ty7GqXbeLRtajmAdhfQFqNV2rp75xk1RNQ9aY1uga63EYwz8tiV5S5csp1TrrrpdRPSs25rLveeZNAWCL77HXoJdBuVWHVHavHe5AufXXd2cWt2QPw6qS8aWMbfoKix4es8t8xNUiQrrWXJVwpRBypgQv7gy4prZFpttDpRJiRUxZxuHSrJPmpeQ9qwYei4AD6kqjuYxbEbpe1UuZxSWXJfoaVv9dFbtR9LQbKrC7zDNSTYpMoVqrityikXH1KZX3o5vnDzaaHQGyFJ9JXJ3ha5UJYXcb2s71AFD3yUQvkSHTjX2nZEYpgsMAEmB85apvwrkcY7kqi6MYvJHMgv4bbJZek7MAzD66CKx6GjaNSsJdthNZpAeiBECaKHBALUsDjWFrTTGgVtsUTJrJxJHFfiuLUeDP4UFWQRaGW65EbCSjov8BQ4Hq2zoHEZggsyTxwxfbWRUHduUbUb8W8MZN73hG6v8n1QfYQePLMoHuUzJbVXioBjryP1kTAovr6kvvKnH4dyHFiXtoUpB3ib1nLKhMycrCoqZxffwBc3E4pogHigK1p5ENnjgqTaN4Wt115D1eW1VBdbUhrVEcg9gQC6MGMsDgfnnaNPqxcSds2' # rubocop:disable Layout/LineLength
              )
            )
          )
        expect(subject['@context'])
          .to include('https://www.w3.org/ns/cid/v1')
      end
    end
  end

  describe '#interactionPolicy' do
    let(:record) { Fabricate(:account) }

    context 'when actor is discoverable' do
      it 'includes an automatic policy allowing everyone' do
        expect(subject).to include('interactionPolicy' => {
          'canFeature' => {
            'automaticApproval' => ['https://www.w3.org/ns/activitystreams#Public'],
          },
        })
      end

      context 'when actor is locked' do
        let(:record) { Fabricate(:account, locked: true) }

        it 'includes an automatic policy allowing followers' do
          expect(subject).to include('interactionPolicy' => {
            'canFeature' => {
              'automaticApproval' => [ActivityPub::TagManager.instance.followers_uri_for(record)],
            },
          })
        end
      end
    end

    context 'when actor is not discoverable' do
      let(:record) { Fabricate(:account, discoverable: false) }

      it 'includes an automatic policy limited to the actor itself' do
        expect(subject).to include('interactionPolicy' => {
          'canFeature' => {
            'automaticApproval' => [ActivityPub::TagManager.instance.uri_for(record)],
          },
        })
      end
    end
  end

  describe 'avatar description' do
    let(:record) { Fabricate(:account, avatar: attachment_fixture('avatar.gif'), avatar_description: 'test') }

    it 'includes an `icon` with the appropraite `summary`' do
      expect(subject).to include('icon' => a_hash_including(
        'summary' => 'test'
      ))
    end
  end
end
