# frozen_string_literal: true

require 'rails_helper'
require 'mastodon/cli/preview_cards'

RSpec.describe Mastodon::CLI::PreviewCards do
  subject { cli.invoke(action, arguments, options) }

  let(:cli) { described_class.new }
  let(:arguments) { [] }
  let(:options) { {} }

  it_behaves_like 'CLI Command'

  describe '#remove' do
    let(:action) { :remove }

    context 'with a preview card on a pinned status' do
      let(:preview_card) { Fabricate(:preview_card, updated_at: 10.years.ago) }
      let(:status) { Fabricate(:status_pin).status }

      before { PreviewCardsStatus.create!(preview_card:, status:) }

      it 'preserves the preview card image' do
        expect { subject }
          .to output_results('Removed media from 0 preview cards')
          .and not_change { preview_card.reload.image.present? }.from(true)
      end
    end

    context 'with relevant preview cards' do
      before do
        Fabricate(:preview_card, updated_at: 10.years.ago, type: :link)
        Fabricate(:preview_card, updated_at: 10.months.ago, type: :photo)
        Fabricate(:preview_card, updated_at: 10.days.ago, type: :photo)
      end

      context 'with no arguments' do
        it 'deletes thumbnails for local preview cards' do
          expect { subject }
            .to output_results(
              'Removed media from 2 preview cards',
              'approx. 119 KB'
            )
        end
      end

      context 'with the --link option' do
        let(:options) { { link: true } }

        it 'deletes thumbnails for local preview cards' do
          expect { subject }
            .to output_results(
              'Removed media from 1 link-type preview cards',
              'approx. 59.6 KB'
            )
        end
      end

      context 'with the --days option' do
        let(:options) { { days: 365 } }

        it 'deletes thumbnails for local preview cards' do
          expect { subject }
            .to output_results(
              'Removed media from 1 preview cards',
              'approx. 59.6 KB'
            )
        end
      end
    end
  end
end
