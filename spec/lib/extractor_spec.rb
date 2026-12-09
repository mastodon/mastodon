# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Extractor do
  describe '#extract_hashtags' do
    subject { described_class.extract_hashtags(text) }

    context 'when text does not have # or ＃' do
      let(:text) { 'a string without hash sign' }

      it { is_expected.to be_empty }
    end

    context 'when text contains an ASCII hashtag' do
      let(:text) { 'hello #world' }

      it { is_expected.to eq %w(world) }
    end

    context 'when text contains a full-width hashtag' do
      let(:text) { 'hello ＃world' }

      it { is_expected.to eq %w(world) }
    end

    context 'when text contains multiple unique hashtags' do
      let(:text) { '#ruby #rails development' }

      it { is_expected.to eq %w(ruby rails) }
    end

    context 'when text has normal hash text before a protocol' do
      let(:text) { '#hashtaghttps://' }

      it { is_expected.to eq %w(hashtag) }
    end
  end

  describe '#extract_mentions_or_lists_with_indices' do
    subject { described_class.extract_mentions_or_lists_with_indices(text) }

    context 'with a domain exceeding the max length' do
      let(:long_domain) { "#{'a' * described_class::MAX_DOMAIN_LENGTH * 2}.com" }
      let(:text) { "@alice@#{long_domain}" }

      it { is_expected.to be_empty }
    end

    context 'with a non-match email address' do
      let(:text) { 'Please contact support@example.com for help' }

      it { is_expected.to be_empty }
    end

    context 'with multiple consecutive at signs' do
      let(:text) { '@@@@@alice' }

      it { is_expected.to contain_exactly({ screen_name: 'alice', indices: [4, 10] }) }
    end

    context 'when text does not have at signs' do
      let(:text) { 'a string without at signs' }

      it { is_expected.to be_empty }
    end

    context 'when text ends with matching character' do
      let(:text) { '@screen_name@' }

      it { is_expected.to be_empty }
    end

    context 'when text includes a mentioned username' do
      let(:text) { '@screen_name' }

      it { is_expected.to contain_exactly({ screen_name: 'screen_name', indices: [0, 12] }) }
    end

    context 'when a block is given' do
      let(:text) { '@screen_name' }

      it 'extracts multiple portions' do
        expect { |probe| described_class.extract_mentions_or_lists_with_indices(text, &probe) }
          .to yield_with_args('screen_name', 0, 12)
      end
    end

    # UASG-004 universal-acceptance domains (one per script), plus a
    # Tibetan example. Copied from uts58's extractor_spec.rb. A mention
    # whose host is one of these should still be recognized.
    funky_domains = [
      'universal-acceptance-test.international',
      'universal-acceptance-test.icu',
      'تجربة-القبول-الشامل.موريتانيا',
      'համընդհանուր-ընկալում-թեստ.հայ',
      'সর্বজনীন-স্বীকৃতির-পরীক্ষা.ভারত',
      'универсальное-принятие-тест.москва',
      'सार्वभौमिक-स्वीकृति-परीक्षण.संगठन',
      'უნივერსალური-თავსობადობის-ტესტი.გე',
      'καθολική-αποδοχή-δοκιμή.ευ',
      'સાર્વત્રિક-સ્વીકૃતિ-પરીક્ષણ.ભારત',
      'ਸਰਵਵਿਆਪਕ-ਪ੍ਰਵਾਨਗੀ-ਪਰਖ.ਭਾਰਤ',
      '다국어도메인이용환경테스트.한국',
      'מבחן-קבלה-אוניברסלי.קום',
      'どこでもつかえる.みんな',
      'ಸಾರ್ವತ್ರಿಕ-ಸ್ವೀಕಾರಾರ್ಹತೆ-ಪರೀಕ್ಷೆ.ಭಾರತ',
      'ユニバーサルアクセプタンス.クラウド',
      'ສາກົນ-ການຍອມຮັບ-ທົດລອງ.ລາວ',
      'സാർവത്രിക-സ്വീകാര്യതാ-പരിശോധന.ഭാരതം',
      'ଯୁନିଭରସାଲ-ଏକସେପ୍ଟନ୍ସ-ଟେଷ୍ଟ.ଭାରତ',
      'විශ්ව-සම්මුති-පිරික්සුම.ලංකා',
      'பொது-ஏற்பு-சோதனை.சிங்கப்பூர்',
      'యూనివర్సల్-ఆమోదం-పరీక్ష.భారత్',
      'ยูเอทดสอบ.ไทย',
      '普遍适用测试.我爱你',
      '普遍適用測試.台灣',
      'ሁለንአቀፍ-ተቀባይነት-ሙከራ.com',
      'ការសាកល្បងទទួលយកជាអន្តរជាតិ.com',
      'အလုံးစုံလက်ခံမှုစမ်းသပ်ချက်.com',
      'ދުނިޔެ-ގަބޫލުކުރާ-ޓެސްޓު.com',
      'universal-acceptance-test.קום',
      'épreuve-acceptation-universelle.org',
      'ཡོངས་ཁྱབ་ངོས་ལེན་བརྟག་དཔྱད.com',
      'ꩰ.com',
    ]

    funky_domains.each do |domain|
      it "extracts the mention @info@#{domain}" do
        text = "@info@#{domain}"
        extracted = described_class.extract_mentions_or_lists_with_indices(text)
        expect(extracted).to eq [
          { screen_name: "info@#{domain}", indices: [0, text.length] },
        ]
      end
    end
  end

  describe '#extract_hashtags_with_indices' do
    subject { described_class.extract_hashtags_with_indices(text) }

    context 'when text does not have # or ＃' do
      let(:text) { 'a string without hash sign' }

      it { is_expected.to be_empty }
    end

    context 'when text is preceded by an ASCII hash' do
      let(:text) { 'hello #world' }

      it { is_expected.to eq [{ hashtag: 'world', indices: [6, 12] }] }
    end

    context 'when text is preceded by a full-width hash' do
      let(:text) { 'hello ＃world' }

      it { is_expected.to eq [{ hashtag: 'world', indices: [6, 12] }] }
    end

    context 'when text has normal hash text before ://' do
      let(:text) { '#hashtag://' }

      it { is_expected.to eq [{ hashtag: 'hashtag', indices: [0, 8] }] }
    end

    context 'when text is before http://' do
      let(:text) { '#hashtaghttp://' }

      it { is_expected.to eq [{ hashtag: 'hashtag', indices: [0, 8] }] }
    end

    context 'when text is before https://' do
      let(:text) { '#hashtaghttps://' }

      it { is_expected.to eq [{ hashtag: 'hashtag', indices: [0, 8] }] }
    end

    context 'with a trailing punctuation mark immediately after a hashtag' do
      let(:text) { 'Check out #development!!!' }

      it { is_expected.to eq([{ hashtag: 'development', indices: [10, 22] }]) }
    end

    context 'with a hashtag containing mixed scripts' do
      let(:text) { '#rubyのコード' }

      it { is_expected.to eq([{ hashtag: 'rubyのコード', indices: [0, 9] }]) }
    end

    context 'with numeric-only hashtags if they resemble numbers' do
      let(:text) { 'This is issue #12345' }

      it { is_expected.to be_empty }
    end

    context 'when a block is given' do
      let(:text) { '#hashtag' }

      it 'extracts multiple portions' do
        expect { |probe| described_class.extract_hashtags_with_indices(text, &probe) }
          .to yield_with_args('hashtag', 0, 8)
      end
    end
  end

  it 'doesnt extract a URI without a schema' do
    text = 'reach me at example.com today'
    expect(described_class.extract_urls_with_indices(text)).to eq []
  end

  it 'doesnt extract a URI without a schema with a full uri' do
    text = 'reach me at example.com today https://example.com'
    expect(described_class.extract_urls_with_indices(text)).to eq [{ indices: [30, 49], url: 'https://example.com' }]
  end

  it 'recognizes two urls' do
    text = 'hello look at this https://joinmastodon.org let me add another one https://joinmastodon.org'
    expect(described_class.extract_urls_with_indices(text))
      .to eq [{ indices: [19, 43], url: 'https://joinmastodon.org' }, { indices: [67, 91], url: 'https://joinmastodon.org' }]
  end

  describe '#extract_entities_with_indices' do
    subject { described_class.extract_entities_with_indices(text) }

    context 'when cashtag is present' do
      let(:text) { '$cashtag' }

      it { is_expected.to be_empty }
    end

    context 'with possible XSS html snippet' do
      let(:text) { 'https://example.com<a>malicious</a>' }

      it { is_expected.to contain_exactly(include(url: 'https://example.com')) }
    end

    context 'with hashtag and xmpp entity nearby' do
      let(:text) { '#chat_now xmpp:alice@example.com' }

      it { is_expected.to contain_exactly(include(hashtag: 'chat_now'), include(url: 'xmpp:alice@example.com')) }
    end
  end

  describe 'extract_xmpp_uris_with_indices' do
    it 'returns an empty array when the text contains no xmpp: scheme' do
      expect(described_class.extract_xmpp_uris_with_indices('no xmpp here')).to eq []
    end

    it 'extracts a stand-alone user@host URI' do
      expect(described_class.extract_xmpp_uris_with_indices('xmpp:user@example.com')).to eq [
        { url: 'xmpp:user@example.com', indices: [0, 21] },
      ]
    end

    it 'extracts a URI with a resource path' do
      text = 'reach me at xmpp:arnt@example.com/desktop today'
      expect(described_class.extract_xmpp_uris_with_indices(text)).to eq [
        { url: 'xmpp:arnt@example.com/desktop', indices: [12, 41] },
      ]
    end

    it 'extracts a URI with Unicode in localpart, host, and resource' do
      text = 'xmpp:grå@grå.org/grønn/blå'
      expect(described_class.extract_xmpp_uris_with_indices(text)).to eq [
        { url: 'xmpp:grå@grå.org/grønn/blå', indices: [0, 26] },
      ]
    end

    it 'extracts a URI with a query string' do
      expect(described_class.extract_xmpp_uris_with_indices('please join xmpp:muc@example.com?join right now')).to eq [
        { url: 'xmpp:muc@example.com?join', indices: [12, 37] },
      ]
    end

    it 'trims a trailing period' do
      expect(described_class.extract_xmpp_uris_with_indices('see xmpp:user@example.com.')).to eq [
        { url: 'xmpp:user@example.com', indices: [4, 25] },
      ]
    end

    it 'trims trailing comma, semicolon and bracket' do
      expect(described_class.extract_xmpp_uris_with_indices('(xmpp:user@example.com),')).to eq [
        { url: 'xmpp:user@example.com', indices: [1, 22] },
      ]
    end

    it 'requires either an @ or a . after the scheme' do
      expect(described_class.extract_xmpp_uris_with_indices('xmpp:foo bar')).to eq []
    end

    it 'rejects a bare scheme with nothing following' do
      expect(described_class.extract_xmpp_uris_with_indices('plain xmpp: nothing here')).to eq []
    end

    it 'does not match xmpp: in the middle of a word' do
      expect(described_class.extract_xmpp_uris_with_indices('fooxmpp:user@example.com')).to eq []
    end

    it 'returns an empty array for nil input' do
      expect(described_class.extract_xmpp_uris_with_indices(nil)).to eq []
    end
  end

  describe 'extract_magnet_uris_with_indices' do
    it 'returns an empty array when the text contains no magnet:? scheme' do
      expect(described_class.extract_magnet_uris_with_indices('no magnet here')).to eq []
    end

    it 'extracts a minimal magnet URI with just xt' do
      expect(described_class.extract_magnet_uris_with_indices('magnet:?xt=urn:btih:abc')).to eq [
        { url: 'magnet:?xt=urn:btih:abc', indices: [0, 23] },
      ]
    end

    it 'extracts a fully populated magnet URI (xt, dn, xl, tr, as)' do
      url  = 'magnet:?xt=urn:btih:c12fe1c06bba254a9dc9f519b335aa7c1367a88a' \
             '&dn=Big+Buck+Bunny&xl=12345&tr=udp%3A%2F%2Ftracker.example.com%3A80' \
             '&as=http%3A%2F%2Fexample.com%2Ffile'
      text = "see #{url} here"
      expect(described_class.extract_magnet_uris_with_indices(text)).to eq [
        { url: url, indices: [4, 4 + url.length] },
      ]
    end

    it 'rejects a magnet URI that does not contain xt=' do
      expect(described_class.extract_magnet_uris_with_indices('magnet:?as=http%3A%2F%2Fexample.com%2Ffile')).to eq []
    end

    it 'rejects a bare magnet: with no query' do
      expect(described_class.extract_magnet_uris_with_indices('plain magnet: nothing here')).to eq []
    end

    it 'trims a trailing period' do
      expect(described_class.extract_magnet_uris_with_indices('see magnet:?xt=urn:btih:abc.')).to eq [
        { url: 'magnet:?xt=urn:btih:abc', indices: [4, 27] },
      ]
    end

    it 'does not match magnet: in the middle of a word' do
      expect(described_class.extract_magnet_uris_with_indices('foomagnet:?xt=urn:btih:abc')).to eq []
    end

    it 'returns an empty array for nil input' do
      expect(described_class.extract_magnet_uris_with_indices(nil)).to eq []
    end
  end

  describe 'extract_webcal_uris_with_indices' do
    it 'returns an empty array when the text contains no webcal: scheme' do
      expect(described_class.extract_webcal_uris_with_indices('no webcal here')).to eq []
    end

    it 'extracts a webcal URI' do
      expect(described_class.extract_webcal_uris_with_indices('webcal://example.com/calendar.ics')).to eq [
        { url: 'webcal://example.com/calendar.ics', indices: [0, 33] },
      ]
    end

    it 'extracts a webcals URI' do
      expect(described_class.extract_webcal_uris_with_indices('webcals://example.com/calendar.ics')).to eq [
        { url: 'webcals://example.com/calendar.ics', indices: [0, 34] },
      ]
    end

    it 'extracts a webcal URI with a path and query' do
      text = 'subscribe webcal://mobilizon.it/@elifinquartet/feed/ics please'
      expect(described_class.extract_webcal_uris_with_indices(text)).to eq [
        { url: 'webcal://mobilizon.it/@elifinquartet/feed/ics', indices: [10, 55] },
      ]
    end

    it 'trims a trailing period' do
      expect(described_class.extract_webcal_uris_with_indices('see webcal://example.com/calendar.ics.')).to eq [
        { url: 'webcal://example.com/calendar.ics', indices: [4, 37] },
      ]
    end

    it 'trims trailing parentheses' do
      expect(described_class.extract_webcal_uris_with_indices('(webcal://example.com/calendar.ics)')).to eq [
        { url: 'webcal://example.com/calendar.ics', indices: [1, 34] },
      ]
    end

    it 'does not match webcal: in the middle of a word' do
      expect(described_class.extract_webcal_uris_with_indices('foowebcal://example.com/calendar.ics')).to eq []
    end

    it 'returns an empty array for nil input' do
      expect(described_class.extract_webcal_uris_with_indices(nil)).to eq []
    end
  end
end
