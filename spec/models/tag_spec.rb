# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Tag do
  it_behaves_like 'Reviewable'

  describe 'Validations' do
    describe 'name' do
      context 'with a new record' do
        subject { Fabricate.build :tag, name: 'original' }

        it { is_expected.to allow_value('changed').for(:name) }
      end

      context 'with an existing record' do
        subject { Fabricate :tag, name: 'original' }

        specify(:aggregate_failures) do
          expect(subject).to allow_value('ORIGINAL').for(:name)
          expect(subject).to_not allow_value('changed').for(:name).with_message(previous_name_error_message)
        end
      end
    end

    describe 'display_name' do
      context 'with a new record' do
        subject { Fabricate.build :tag, name: 'original', display_name: 'OriginalDisplayName' }

        it { is_expected.to allow_value('ChangedDisplayName').for(:display_name) }
      end

      context 'with an existing record' do
        subject { Fabricate :tag, name: 'original', display_name: 'OriginalDisplayName' }

        specify(:aggregate_failures) do
          expect(subject).to allow_value('ORIGINAL').for(:display_name)
          expect(subject).to_not allow_value('ChangedDisplayName').for(:display_name).with_message(previous_name_error_message)
        end
      end
    end

    def previous_name_error_message
      I18n.t('tags.does_not_match_previous_name')
    end

    describe 'when skipping normalizations' do
      subject { described_class.new }

      before { subject.attributes[:name] = name }

      context 'with a # in string' do
        let(:name) { '#hello_world' }

        it { is_expected.to_not be_valid }
      end

      context 'with a . in string' do
        let(:name) { '.abcdef123' }

        it { is_expected.to_not be_valid }
      end

      context 'with a space in string' do
        let(:name) { 'hello world' }

        it { is_expected.to_not be_valid }
      end
    end

    it { is_expected.to allow_value('ａｅｓｔｈｅｔｉｃ').for(:name) }
  end

  describe 'Normalizations' do
    it { is_expected.to normalize(:display_name).from('#HelloWorld').to('HelloWorld') }
    it { is_expected.to normalize(:display_name).from('Hello❤️World').to('HelloWorld') }

    it { is_expected.to normalize(:name).from('#hello_world').to('hello_world') }
    it { is_expected.to normalize(:name).from('hello world').to('helloworld') }
    it { is_expected.to normalize(:name).from('.abcdef123').to('abcdef123') }
  end

  describe 'HASHTAG_RE' do
    subject { described_class::HASHTAG_RE.match(text)&.to_s }

    context 'with a URL anchor containing non-hashtag characters' do
      let(:text) { 'Check this out https://medium.com/@alice/some-article#.abcdef123' }

      it { is_expected.to be_nil }
    end

    context 'with a hashtag-like URL anchor' do
      let(:text) { 'https://en.wikipedia.org/wiki/Ghostbusters_(song)#Lawsuit' }

      it { is_expected.to be_nil }
    end

    context 'with a URL anchor after a numeral' do
      let(:text) { 'https://gcc.gnu.org/bugzilla/show_bug.cgi?id=111895#c4' }

      it { is_expected.to be_nil }
    end

    context 'with a URL anchor after a non-ASCII character' do
      let(:text) { 'https://example.org/testé#foo' }

      it { is_expected.to be_nil }
    end

    context 'with a URL anchor after an empty query parameter' do
      let(:text) { 'https://en.wikipedia.org/wiki/Ghostbusters_(song)?foo=#Lawsuit' }

      it { is_expected.to be_nil }
    end

    context 'with a URL anchor after a dot' do
      let(:text) { 'https://en.wikipedia.org/wiki/Google_LLC_v._Oracle_America,_Inc.#Decision' }

      it { is_expected.to be_nil }
    end

    context 'with a middle dot at the start of a hashtag' do
      let(:text) { 'hello #·one·two·three' }

      it { is_expected.to be_nil }
    end

    context 'with a purely numeric hashtag' do
      let(:text) { 'hello #0123456' }

      it { is_expected.to be_nil }
    end

    context 'with a hashtag preceded by a non-breaking space' do
      let(:text) { 'test #foo' }

      it { is_expected.to eq '#foo' }
    end

    context 'with full-width letters and a leading byte order mark' do
      let(:text) { '﻿this is #ａｅｓｔｈｅｔｉｃ' }

      it { is_expected.to eq '#ａｅｓｔｈｅｔｉｃ' }
    end

    context 'with a full-width hash and letters' do
      let(:text) { 'this is ＃ｆｏｏ' }

      it { is_expected.to eq '＃ｆｏｏ' }
    end

    context 'with digits at the start of a hashtag' do
      let(:text) { 'hello #3d' }

      it { is_expected.to eq '#3d' }
    end

    context 'with digits in the middle of a hashtag' do
      let(:text) { 'hello #l33ts35k' }

      it { is_expected.to eq '#l33ts35k' }
    end

    context 'with digits at the end of a hashtag' do
      let(:text) { 'hello #world2016' }

      it { is_expected.to eq '#world2016' }
    end

    context 'with an underscore at the start of a hashtag' do
      let(:text) { 'hello #_test' }

      it { is_expected.to eq '#_test' }
    end

    context 'with an underscore at the end of a hashtag' do
      let(:text) { 'hello #test_' }

      it { is_expected.to eq '#test_' }
    end

    context 'with underscores in the middle of a hashtag' do
      let(:text) { 'hello #one_two_three' }

      it { is_expected.to eq '#one_two_three' }
    end

    context 'with middle dots within a hashtag' do
      let(:text) { 'hello #one·two·three' }

      it { is_expected.to eq '#one·two·three' }
    end

    context 'with Japanese characters and middle dots' do
      let(:text) { 'testing #ぼっち・ざ・ろっく' }

      it { is_expected.to eq '#ぼっち・ざ・ろっく' }
    end

    context 'with a zero-width non-joiner within a hashtag' do
      let(:text) { 'just add #نرم‌افزار and' }

      it { is_expected.to eq '#نرم‌افزار' }
    end

    context 'with a trailing middle dot' do
      let(:text) { 'hello #one·two·three·' }

      it { is_expected.to eq '#one·two·three' }
    end

    context 'with a hashtag following text ending in ß' do
      let(:text) { 'Hello toß #ruby' }

      it { is_expected.to eq '#ruby' }
    end

    context 'with uppercase characters in a hashtag' do
      let(:text) { 'Hello #rubyOnRails' }

      it { is_expected.to eq '#rubyOnRails' }
    end
  end

  describe '#to_param' do
    it 'returns name' do
      tag = Fabricate(:tag, name: 'foo')
      expect(tag.to_param).to eq 'foo'
    end
  end

  describe '#indexable?' do
    it 'returns whether the name is short enough to index' do
      expect(Fabricate.build(:tag, name: 'a' * described_class::MAX_INDEXABLE_LENGTH))
        .to be_indexable
      expect(Fabricate.build(:tag, name: 'a' * (described_class::MAX_INDEXABLE_LENGTH + 1)))
        .to_not be_indexable
    end
  end

  describe '#formatted_name' do
    it 'returns name with a proceeding hash symbol' do
      tag = Fabricate(:tag, name: 'foo')
      expect(tag.formatted_name).to eq '#foo'
    end

    it 'returns display_name with a proceeding hash symbol, if display name present' do
      tag = Fabricate(:tag, name: 'foobar', display_name: 'FooBar')
      expect(tag.formatted_name).to eq '#FooBar'
    end
  end

  describe '.recently_used' do
    let(:account) { Fabricate(:account) }
    let(:other_person_status) { Fabricate(:status) }
    let(:out_of_range) { Fabricate(:status, account: account) }
    let(:older_in_range) { Fabricate(:status, account: account) }
    let(:newer_in_range) { Fabricate(:status, account: account) }
    let(:unused_tag) { Fabricate(:tag) }
    let(:used_tag_one) { Fabricate(:tag) }
    let(:used_tag_two) { Fabricate(:tag) }
    let(:used_tag_on_out_of_range) { Fabricate(:tag) }

    before do
      stub_const 'Tag::RECENT_STATUS_LIMIT', 2

      other_person_status.tags << used_tag_one

      out_of_range.tags << used_tag_on_out_of_range

      older_in_range.tags << used_tag_one
      older_in_range.tags << used_tag_two

      newer_in_range.tags << used_tag_one
    end

    it 'returns tags used by account within last X statuses ordered most used first' do
      results = described_class.recently_used(account)

      expect(results)
        .to eq([used_tag_one, used_tag_two])
    end
  end

  describe '.find_normalized' do
    it 'returns tag for a multibyte case-insensitive name' do
      upcase_string   = 'abcABCａｂｃＡＢＣやゆよ'
      downcase_string = 'abcabcａｂｃａｂｃやゆよ'

      tag = Fabricate(:tag, name: downcase_string)
      expect(described_class.find_normalized(upcase_string)).to eq tag
    end
  end

  describe '.not_featured_by' do
    let!(:account) { Fabricate(:account) }
    let!(:fun) { Fabricate(:tag, name: 'fun') }
    let!(:games) { Fabricate(:tag, name: 'games') }

    before do
      Fabricate :featured_tag, account: account, name: 'games'
      Fabricate :featured_tag, name: 'fun'
    end

    it 'returns tags not featured by the account' do
      results = described_class.not_featured_by(account)

      expect(results)
        .to include(fun)
        .and not_include(games)
    end
  end

  describe '.matches_name' do
    it 'returns tags for multibyte case-insensitive names' do
      upcase_string   = 'abcABCａｂｃＡＢＣやゆよ'
      downcase_string = 'abcabcａｂｃａｂｃやゆよ'

      tag = Fabricate(:tag, name: downcase_string)
      expect(described_class.matches_name(upcase_string)).to eq [tag]
    end

    it 'uses the LIKE operator' do
      result = %q[SELECT "tags".* FROM "tags" WHERE LOWER("tags"."name") LIKE LOWER('100abc%')]
      expect(described_class.matches_name('100%abc').to_sql).to eq result
    end
  end

  describe '.indexable' do
    it 'returns tags with names short enough to index' do
      short_tag = Fabricate(:tag, name: 'a' * described_class::MAX_INDEXABLE_LENGTH)
      long_tag = Fabricate(:tag, name: 'b' * (described_class::MAX_INDEXABLE_LENGTH + 1))

      expect(described_class.indexable)
        .to include(short_tag)
        .and not_include(long_tag)
    end
  end

  describe '.matching_name' do
    it 'returns tags for multibyte case-insensitive names' do
      upcase_string   = 'abcABCａｂｃＡＢＣやゆよ'
      downcase_string = 'abcabcａｂｃａｂｃやゆよ'

      tag = Fabricate(:tag, name: downcase_string)
      expect(described_class.matching_name(upcase_string)).to eq [tag]
    end
  end

  describe '.find_or_create_by_names' do
    context 'when called with a block' do
      let(:upcase_string) { 'abcABCａｂｃＡＢＣやゆよ' }
      let(:downcase_string) { 'abcabcａｂｃａｂｃやゆよ' }
      let(:args) { [upcase_string, downcase_string] }

      it 'runs the block once per normalized tag regardless of duplicates' do
        expect { |block| described_class.find_or_create_by_names(args, &block) }
          .to yield_control.once
      end
    end

    context 'when passed an array' do
      it 'creates multiples tags' do
        expect { described_class.find_or_create_by_names(%w(tips tags toes)) }
          .to change(described_class, :count).by(3)
      end
    end

    context 'when passed a string' do
      it 'creates a single tag' do
        expect { described_class.find_or_create_by_names('test') }
          .to change(described_class, :count).by(1)
      end
    end
  end

  describe '.find_or_create_by_names_race_condition' do
    it 'handles simultaneous inserts of the same tag in different cases without error' do
      tag_name_upper = 'Rails'
      tag_name_lower = 'rails'

      multi_threaded_execution(2) do |index|
        described_class.find_or_create_by_names(index.zero? ? tag_name_upper : tag_name_lower)
      end

      tags = described_class.where('lower(name) = ?', tag_name_lower.downcase)
      expect(tags.count).to eq(1)
      expect(tags.first.name.downcase).to eq(tag_name_lower.downcase)
    end
  end

  describe '.search_for' do
    it 'finds tag records with matching names' do
      tag = Fabricate(:tag, name: 'match')
      _miss_tag = Fabricate(:tag, name: 'miss')

      results = described_class.search_for('match')

      expect(results).to eq [tag]
    end

    it 'finds tag records in case insensitive' do
      tag = Fabricate(:tag, name: 'MATCH')
      _miss_tag = Fabricate(:tag, name: 'miss')

      results = described_class.search_for('match')

      expect(results).to eq [tag]
    end

    it 'finds tag records from padded term queries' do
      tag = Fabricate(:tag, name: 'MATCH')
      _miss_tag = Fabricate(:tag, name: 'miss')

      results = described_class.search_for('  match  ')

      expect(results)
        .to contain_exactly(tag)
    end

    it 'handles nil query' do
      results = described_class.search_for(nil)

      expect(results)
        .to be_empty
    end

    it 'finds the exact matching tag as the first item' do
      similar_tag = Fabricate(:tag, name: 'matchlater', reviewed_at: Time.now.utc)
      tag = Fabricate(:tag, name: 'match', reviewed_at: Time.now.utc)

      results = described_class.search_for('match')

      expect(results).to eq [tag, similar_tag]
    end

    it 'finds only listable tags' do
      tag = Fabricate(:tag, name: 'match')
      _miss_tag = Fabricate(:tag, name: 'matchunlisted', listable: false)

      results = described_class.search_for('match')

      expect(results).to eq [tag]
    end

    it 'finds non-listable tags as well via option' do
      tag = Fabricate(:tag, name: 'match')
      unlisted_tag = Fabricate(:tag, name: 'matchunlisted', listable: false)

      results = described_class.search_for('match', 5, 0, exclude_unlistable: false)

      expect(results).to eq [tag, unlisted_tag]
    end

    it 'excludes non reviewed tags via option' do
      unreviewed_exact_tag = Fabricate(:tag, name: 'match', reviewed_at: nil)
      unreviewed_excess_tag = Fabricate(:tag, name: 'matchunreviewed', reviewed_at: nil)
      reviewed_excess_tag = Fabricate(:tag, name: 'matchreviewed', reviewed_at: 5.days.ago)

      results = described_class.search_for('match', 5, 0, exclude_unreviewed: true)

      expect(results)
        .to include(reviewed_excess_tag)
        .and include(unreviewed_exact_tag)
        .and not_include(unreviewed_excess_tag)
    end
  end
end
