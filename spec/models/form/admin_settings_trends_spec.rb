# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Form::AdminSettings do
  describe 'trend settings' do
    it { is_expected.to allow_value('1').for(:trends_statuses_threshold) }
    it { is_expected.to_not allow_value('0').for(:trends_statuses_threshold) }
    it { is_expected.to allow_value('168').for(:trends_statuses_score_halflife_hours) }
    it { is_expected.to_not allow_value('169').for(:trends_statuses_score_halflife_hours) }
    it { is_expected.to allow_value('1').for(:trends_tags_threshold) }
    it { is_expected.to_not allow_value('0').for(:trends_tags_threshold) }
    it { is_expected.to allow_value('100').for(:trends_links_threshold) }
    it { is_expected.to_not allow_value('101').for(:trends_links_threshold) }
    it 'saves values as integers' do
      form = described_class.new(
        trends_statuses_threshold: '2',
        trends_statuses_score_halflife_hours: '3',
        trends_tags_threshold: '4',
        trends_links_threshold: '6'
      )

      expect { form.save }
        .to change(Setting, :trends_statuses_threshold).from(5).to(2)
        .and change(Setting, :trends_statuses_score_halflife_hours).from(1).to(3)
        .and change(Setting, :trends_tags_threshold).from(5).to(4)
        .and change(Setting, :trends_links_threshold).from(5).to(6)
    end
  end
end
