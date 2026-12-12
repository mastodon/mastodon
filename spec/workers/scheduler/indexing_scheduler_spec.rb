# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Scheduler::IndexingScheduler do
  let(:worker) { described_class.new }

  describe 'perform' do
    it 'runs without error' do
      expect { worker.perform }.to_not raise_error
    end

    context 'when importing one index fails' do
      before do
        allow(Chewy).to receive(:enabled?).and_return(true)
        allow(TagsIndex).to receive(:import!).and_raise(Chewy::ImportFailed.new(TagsIndex, {}))
        allow(StatusesIndex).to receive(:import!)

        redis.sadd('chewy:queue:TagsIndex', '1')
        redis.sadd('chewy:queue:StatusesIndex', '2')
      end

      it 'imports the other indexes and raises the error' do
        expect { worker.perform }
          .to raise_error(described_class::ImportFailedError, /\ATagsIndex: Chewy::ImportFailed: /) do |error|
            expect(error.cause).to be_a(Chewy::ImportFailed)
          end

        expect(StatusesIndex)
          .to have_received(:import!).with(['2'])
        expect(redis.smembers('chewy:queue:TagsIndex'))
          .to eq ['1']
        expect(redis.smembers('chewy:queue:StatusesIndex'))
          .to be_empty
      end
    end

    context 'when importing several indexes fails' do
      before do
        allow(Chewy).to receive(:enabled?).and_return(true)
        allow(TagsIndex).to receive(:import!).and_raise(Chewy::ImportFailed.new(TagsIndex, {}))
        allow(StatusesIndex).to receive(:import!).and_raise(Chewy::ImportFailed.new(StatusesIndex, {}))

        redis.sadd('chewy:queue:TagsIndex', '1')
        redis.sadd('chewy:queue:StatusesIndex', '2')
      end

      it 'raises one error naming every failed index' do
        expect { worker.perform }
          .to raise_error(described_class::ImportFailedError) do |error|
            expect(error.errors.keys).to eq [TagsIndex, StatusesIndex]
            expect(error.message).to include('TagsIndex: ', 'StatusesIndex: ')
          end
      end
    end
  end
end
