# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ModerationSubscriptions::FiresSyncService do
  subject { described_class.new }

  context 'with a Fires subscription' do
    let(:moderation_subscription) { Fabricate(:moderation_subscription, type: :fires, url: 'https://fires.example/datasets/dni-list') }

    context 'when the Fires Dataset exists' do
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

      let(:snapshot_item) do
        {
          '@context': [
            'https://www.w3.org/ns/activitystreams',
            'https://fires.fedimod.org/context/fires.jsonld',
          ],
          id: 'snapshot_id',
          type: 'Collection',
          summary: 'Snapshot for test dataset',
          dataset: 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9',
          totalItems: 3,
          updated: Time.zone.now.to_date,
          changes: 'changes something',
          orderedItems: 'ordered items something',
        }.to_json
      end

      before do
        moderation_subscription.advisories.create!(target_type: :domain, target_key: 'benign.com', action: :reject)

        stub_request(:get, moderation_subscription.url)
          .to_return(status: 200, headers: { 'Content-Type': 'application/json' }, body: raw_json)

        stub_request(:get, 'https://fires.example/datasets/3102b05b-55e0-4f79-9672-fa7bf8bfd7e9/snapshot')
          .to_return(status: 200, headers: { 'Content-Type': 'application/json' }, body: snapshot_item)
      end

      it do
        expect(subject.call(moderation_subscription))
          .to be(true)
      end
    end
  end
end
