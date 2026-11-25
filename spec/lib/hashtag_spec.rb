# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Hashtag do
  describe '.normalize' do
    subject { described_class.normalize(text) }

    context 'with full-width Latin characters' do
      let(:text) { 'Ｓｙｎｔｈｗａｖｅ' }

      it { is_expected.to eq 'synthwave' }
    end

    context 'with half-width Katakana characters' do
      let(:text) { 'ｼｰｻｲﾄﾞﾗｲﾅｰ' }

      it { is_expected.to eq 'シーサイドライナー' }
    end

    context 'with modified Latin characters' do
      let(:text) { 'BLÅHAJ' }

      it { is_expected.to eq 'blahaj' }
    end

    context 'with invalid characters' do
      let(:text) { '#foo' }

      it { is_expected.to eq 'foo' }
    end

    context 'with valid characters' do
      let(:text) { 'a·b' }

      it { is_expected.to eq 'a·b' }
    end
  end

  describe 'EXTRACTION_RE' do
    subject { described_class::EXTRACTION_RE.match(text)&.to_s }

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
end
