# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PublicStatusesIndex do
  context 'when elasticsearch is enabled', :search do
    describe 'indexing records' do
      it 'indexes records from scope' do
        expect { Fabricate :status, visibility: :public }
          .to change(described_class, :count).by(1)
      end

      it 'indexes records with tags too long to index' do
        expect { Fabricate :status, visibility: :public, tags: [Fabricate(:tag, name: 'a' * 32_767)] }
          .to change(described_class, :count).by(1)
      end
    end
  end

  describe 'Composing documents' do
    let(:status) { Fabricate(:status, tags: [short_tag, long_tag]) }
    let(:short_tag) { Fabricate(:tag, name: 'short') }
    let(:long_tag) { Fabricate(:tag, name: 'a' * (Tag::MAX_INDEXABLE_LENGTH + 1)) }

    it 'leaves out tags too long to index' do
      expect(described_class.compose(status))
        .to include('tags' => ['short'])
    end
  end

  describe 'Searching the index' do
    before do
      mock_elasticsearch_response(described_class, raw_response)
    end

    it 'returns results from a query' do
      results = described_class.query(match: { name: 'status' })

      expect(results).to eq []
    end
  end

  def raw_response
    {
      took: 3,
      hits: {
        hits: [
          {
            _id: '0',
            _score: 1.6375021,
          },
        ],
      },
    }
  end
end
