# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ModerationSubscriptions::FiresSyncService do
  subject { described_class.new }

  context 'with a FIRES subscription' do
    let(:moderation_subscription) { Fabricate(:moderation_subscription, type: :fires, url: 'https://fires.example/datasets/dni-list') }

    let(:raw_json) do
      {
        '@context': [
          'https://www.w3.org/ns/activitystreams',
          'https://fires.fedimod.org/context/fires.jsonld',
        ],
        id: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9',
        url: 'https://fires.example/datasets/dni-list',
        type: 'Dataset',
        name: 'DNI List',
        summary: 'Contains moderation recommendations for handling the worst-of-the-worst of federating servers',
        content: 'An optional fuller description for this dataset. Can contain <strong>html</strong>',
        endpoints: {
          changes: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/changes',
          snapshot: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/snapshot',
        },
      }.to_json
    end

    before do
      stub_request(:get, moderation_subscription.url)
        .to_return(status: 200, headers: { 'Content-Type': 'application/json' }, body: raw_json)
    end

    context 'when fetching the FIRES subscription for the first time' do
      let(:snapshot_item) do
        {
          '@context': [
            'https://www.w3.org/ns/activitystreams',
            'https://fires.fedimod.org/context/fires.jsonld',
          ],
          id: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/snapshot',
          type: 'Collection',
          summary: 'Snapshot for test dataset',
          dataset: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9',
          totalItems: 3,
          updated: Time.zone.now.to_date,
          changes: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/changes?since=1234',
          orderedItems: [
            {
              id: '1234',
              type: 'Recommendation',
              entityKind: 'domain',
              entityKey: 'evil.example.com',
              recommendedPolicy: 'drop',
            },
            {
              id: '124',
              type: 'Recommendation',
              entityKind: 'domain',
              entityKey: 'mistake2.example.com',
              recommendedPolicy: 'reject',
            },
            {
              id: '123',
              type: 'Recommendation',
              entityKind: 'domain',
              entityKey: 'mistake.example.com',
              recommendedPolicy: 'drop',
            },
          ],
        }.to_json
      end

      before do
        moderation_subscription.advisories.create!(target_type: :domain, target_key: 'benign.com', action: :reject)

        stub_request(:get, 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/snapshot')
          .to_return(status: 200, headers: { 'Content-Type': 'application/json' }, body: snapshot_item)
      end

      it 'discards obsolete advisories, correctly creates the expected advisories and updates the metadata' do
        expect(subject.call(moderation_subscription))
          .to be(true)

        expect(moderation_subscription.advisories).to contain_exactly(
          have_attributes(
            target_type: 'domain',
            target_key: 'evil.example.com',
            action: 'reject'
          ),
          have_attributes(
            target_type: 'domain',
            target_key: 'mistake.example.com',
            action: 'reject'
          ),
          have_attributes(
            target_type: 'domain',
            target_key: 'mistake2.example.com',
            action: 'reject'
          )
        )

        expect(moderation_subscription.next_changes_url)
          .to eq 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/changes?since=1234'
      end
    end
  end
end
