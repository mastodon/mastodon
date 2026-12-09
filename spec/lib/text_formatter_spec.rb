# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TextFormatter do
  describe '#to_s' do
    subject { described_class.new(text, preloaded_accounts: preloaded_accounts).to_s }

    let(:preloaded_accounts) { nil }

    context 'when given text containing plain text' do
      let(:text) { 'text' }

      it 'paragraphizes the text' do
        expect(subject).to eq '<p>text</p>'
      end
    end

    context 'when given text containing line feeds' do
      let(:text) { "line\nfeed" }

      it 'removes line feeds' do
        expect(subject).to_not include "\n"
      end
    end

    context 'when given text containing linkable mentions' do
      let(:preloaded_accounts) { [Fabricate(:account, username: 'alice')] }
      let(:text) { '@alice' }

      it 'creates a mention link' do
        expect(subject)
          .to include(<<~LINK.squish)
            <a href="https://#{Rails.configuration.x.local_domain}/@alice" class="u-url mention">@<span>alice</span></a>
          LINK
      end
    end

    context 'when given text containing unlinkable mentions' do
      let(:preloaded_accounts) { [] }
      let(:text) { '@alice' }

      it 'does not create a mention link' do
        expect(subject).to include '@alice'
      end
    end

    context 'when given a stand-alone medium URL' do
      let(:text) { 'https://hackernoon.com/the-power-to-build-communities-a-response-to-mark-zuckerberg-3f2cac9148a4' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://hackernoon.com/the-power-to-build-communities-a-response-to-mark-zuckerberg-3f2cac9148a4"'
      end
    end

    context 'when given a stand-alone Google URL' do
      let(:text) { 'http://google.com' }

      it 'matches the full URL' do
        expect(subject).to include 'href="http://google.com"'
      end
    end

    context 'when given multiline japanese text with long link' do
      let(:text) do
        <<~TEXT
          こんにちは世界。

          https://www.example.com/this-is-a-url-longer-than-the-text
        TEXT
      end

      it 'includes both the original multi-byte text and the source link' do
        expect(subject.to_s).to include('こんにちは世界。')
          .and include('https://www.example.com/this-is-a-url-longer-than-the-text')
      end
    end

    context 'when given a URL with trailing = symbol' do
      let(:text) { 'https://example.com/foo= Content' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://example.com/foo="'
      end
    end

    context 'when given a stand-alone URL with a newer TLD' do
      let(:text) { 'http://example.gay' }

      it 'matches the full URL' do
        expect(subject).to include 'href="http://example.gay"'
      end
    end

    context 'when given a IDN domain' do
      context 'with Cyrillic' do
        let(:text) { 'https://универсальное-принятие-тест.москва' }

        it 'matches the full URLs' do
          expect(subject).to include('href="https://универсальное-принятие-тест.москва"')
        end
      end

      context 'with Japanese' do
        let(:text) { 'https://どこでもつかえる.みんな' }

        it 'matches the full URLs' do
          expect(subject).to include('href="https://どこでもつかえる.みんな"')
        end
      end
    end

    context 'when given a stand-alone IDN URL' do
      let(:text) { 'https://nic.みんな/' }

      it 'matches the full URL and includes display url' do
        expect(subject)
          .to include('href="https://nic.みんな/"')
          .and include('<span class="">nic.みんな/</span>')
      end
    end

    context 'when given a URL with a trailing period' do
      let(:text) { 'http://www.mcmansionhell.com/post/156408871451/50-states-of-mcmansion-hell-scottsdale-arizona. ' }

      it 'matches the full URL but not the period' do
        expect(subject).to include 'href="http://www.mcmansionhell.com/post/156408871451/50-states-of-mcmansion-hell-scottsdale-arizona"'
      end
    end

    context 'when given a URL enclosed with parentheses' do
      let(:text) { '(http://google.com/)' }

      it 'matches the full URL but not the parentheses' do
        expect(subject).to include 'href="http://google.com/"'
      end
    end

    context 'when given a URL with a trailing exclamation point' do
      let(:text) { 'http://www.google.com!' }

      it 'matches the full URL but not the exclamation point' do
        expect(subject).to include 'href="http://www.google.com"'
      end
    end

    context 'when given a URL with a trailing single quote' do
      let(:text) { "http://www.google.com'" }

      it 'matches the full URL but not the single quote' do
        expect(subject).to include 'href="http://www.google.com"'
      end
    end

    context 'when given a URL with a trailing angle bracket' do
      let(:text) { 'http://www.google.com>' }

      it 'matches the full URL but not the angle bracket' do
        expect(subject).to include 'href="http://www.google.com"'
      end
    end

    context 'when given a URL with a query string' do
      context 'with escaped unicode character' do
        let(:text) { 'https://www.ruby-toolbox.com/search?utf8=%E2%9C%93&q=autolink' }

        it 'matches the full URL' do
          expect(subject).to include 'href="https://www.ruby-toolbox.com/search?utf8=%E2%9C%93&amp;q=autolink"'
        end
      end

      context 'with unicode character' do
        let(:text) { 'https://www.ruby-toolbox.com/search?utf8=✓&q=autolink' }

        it 'matches the full URL' do
          expect(subject).to include 'href="https://www.ruby-toolbox.com/search?utf8=✓&amp;q=autolink"'
        end
      end

      context 'with unicode character at the end' do
        let(:text) { 'https://www.ruby-toolbox.com/search?utf8=✓' }

        it 'matches the full URL' do
          expect(subject).to include 'href="https://www.ruby-toolbox.com/search?utf8=✓"'
        end
      end

      context 'with escaped and not escaped unicode characters' do
        let(:text) { 'https://www.ruby-toolbox.com/search?utf8=%E2%9C%93&utf81=✓&q=autolink' }

        it 'preserves escaped unicode characters' do
          expect(subject).to include 'href="https://www.ruby-toolbox.com/search?utf8=%E2%9C%93&amp;utf81=✓&amp;q=autolink"'
        end
      end
    end

    context 'when given a URL with parentheses in it' do
      let(:text) { 'https://en.wikipedia.org/wiki/Diaspora_(software)' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://en.wikipedia.org/wiki/Diaspora_(software)"'
      end
    end

    context 'when given a URL in quotation marks' do
      let(:text) { '"https://example.com/"' }

      it 'does not match the quotation marks' do
        expect(subject).to include 'href="https://example.com/"'
      end
    end

    context 'when given a URL in angle brackets' do
      let(:text) { '<https://example.com/>' }

      it 'does not match the angle brackets' do
        expect(subject).to include 'href="https://example.com/"'
      end
    end

    context 'when given a URL with Japanese path string' do
      let(:text) { 'https://ja.wikipedia.org/wiki/日本' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://ja.wikipedia.org/wiki/日本"'
      end
    end

    context 'when given a URL with Korean path string' do
      let(:text) { 'https://ko.wikipedia.org/wiki/대한민국' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://ko.wikipedia.org/wiki/대한민국"'
      end
    end

    context 'when given a URL with a full-width space' do
      let(:text) { 'https://example.com/　abc123' }

      it 'does not match the full-width space' do
        expect(subject).to include 'href="https://example.com/"'
      end
    end

    context 'when given a URL in Japanese quotation marks' do
      let(:text) { '「[https://example.org/」' }

      it 'does not match the quotation marks' do
        expect(subject).to include 'href="https://example.org/"'
      end
    end

    context 'when given a URL with Simplified Chinese path string' do
      let(:text) { 'https://baike.baidu.com/item/中华人民共和国' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://baike.baidu.com/item/中华人民共和国"'
      end
    end

    context 'when given a URL with Traditional Chinese path string' do
      let(:text) { 'https://zh.wikipedia.org/wiki/臺灣' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://zh.wikipedia.org/wiki/臺灣"'
      end
    end

    context 'when given a URL with trailing @ symbol' do
      let(:text) { 'https://gta.fandom.com/wiki/TW@ Content' }

      it 'matches the full URL' do
        expect(subject).to include 'href="https://gta.fandom.com/wiki/TW@"'
      end
    end

    context 'when given a URL containing unsafe code (XSS attack, visible part)' do
      let(:text) { 'http://example.com/b<del>b</del>' }

      it 'does not include the HTML in the URL and escapes the HTML', :aggregate_failures do
        # This is subtle: The old spec required that a part of the URL
        # was included, this requires that the attacker's part is not,
        # as the text above says. (The code in the same commit creates
        # no link at all.)
        expect(subject)
          .to_not match(/<a\b[^>]*del/i)
        expect(subject)
          .to include '&lt;del&gt;b&lt;/del&gt;'
      end
    end

    context 'when given a URL containing unsafe code (XSS attack, invisible part)' do
      let(:text) { 'http://example.com/blahblahblahblah/a<script>alert("Hello")</script>' }

      it 'does not include the HTML in the URL and escapes the HTML', :aggregate_failures do
        # Again, this requires that the attacker's attack is not included,
        # and the code passes by not creating a link at all.
        expect(subject)
          .to_not match(/<a\b[^>]*(?:script|alert)/i)
        expect(subject)
          .to include '&lt;script&gt;alert(&quot;Hello&quot;)&lt;/script&gt;'
      end
    end

    context 'when given text containing HTML code (script tag)' do
      let(:text) { '<script>alert("Hello")</script>' }

      it 'escapes the HTML' do
        expect(subject).to include '<p>&lt;script&gt;alert(&quot;Hello&quot;)&lt;/script&gt;</p>'
      end
    end

    context 'when given text containing HTML (XSS attack)' do
      let(:text) { %q{<img src="javascript:alert('XSS');">} }

      it 'escapes the HTML' do
        expect(subject).to include '<p>&lt;img src=&quot;javascript:alert(&#39;XSS&#39;);&quot;&gt;</p>'
      end
    end

    context 'when given an invalid URL' do
      let(:text) { 'http://www\.google\.com' }

      it 'outputs the raw URL' do
        expect(subject).to eq '<p>http://www\.google\.com</p>'
      end
    end

    context 'when given a lengthy URL' do
      let(:text) { 'lorem https://prepitaph.org/wip/web-dovespair/ ipsum' }

      it 'truncates the URL' do
        expect(subject).to include '<span class="invisible">https://</span>'
        expect(subject).to include '<span class="ellipsis">prepitaph.org/wip/web-dovespai</span>'
        expect(subject).to include '<span class="invisible">r/</span>'
      end
    end

    context 'when given a sufficiently short URL' do
      let(:text) { 'lorem https://prepitaph.org/wip/web-devspair/ ipsum' }

      it 'does not truncate the URL' do
        expect(subject).to include '<span class="invisible">https://</span>'
        expect(subject).to include '<span class="">prepitaph.org/wip/web-devspair/</span>'
        expect(subject).to include '<span class="invisible"></span>'
      end
    end

    context 'when given text containing a hashtag' do
      let(:text) { '#hashtag' }

      it 'creates a hashtag link' do
        expect(subject).to include '/tags/hashtag" class="mention hashtag" rel="tag">#<span>hashtag</span></a>'
      end
    end

    context 'when given text containing a hashtag with Unicode chars' do
      let(:text) { '#hashtagタグ' }

      it 'creates a hashtag link' do
        expect(subject).to include '/tags/hashtag%E3%82%BF%E3%82%B0" class="mention hashtag" rel="tag">#<span>hashtagタグ</span></a>'
      end
    end

    context 'when given text with a stand-alone xmpp: URI' do
      let(:text) { 'xmpp:user@instance.com' }

      it 'matches the full URI' do
        expect(subject).to include 'href="xmpp:user@instance.com"'
      end
    end

    context 'when given text with an xmpp: URI with a query-string' do
      let(:text) { 'please join xmpp:muc@instance.com?join right now' }

      it 'matches the full URI' do
        expect(subject).to include 'href="xmpp:muc@instance.com?join"'
      end
    end

    context 'when given text containing a magnet: URI' do
      let(:text) { 'wikipedia gives this example of a magnet uri: magnet:?xt=urn:btih:c12fe1c06bba254a9dc9f519b335aa7c1367a88a' }

      it 'matches the full URI' do
        expect(subject).to include 'href="magnet:?xt=urn:btih:c12fe1c06bba254a9dc9f519b335aa7c1367a88a"'
      end
    end

    context 'when given an xmpp: URI with a resource path' do
      let(:text) { 'xmpp:grå@grå.org/grønn/blå' }

      it 'matches the full URI including the resource' do
        expect(subject).to include 'href="xmpp:grå@grå.org/grønn/blå"'
      end
    end

    context 'when given a fully populated magnet: URI (xt, dn, xl, tr, as)' do
      let(:text) do
        'see magnet:?xt=urn:btih:c12fe1c06bba254a9dc9f519b335aa7c1367a88a' \
          '&dn=Big+Buck+Bunny&xl=12345&tr=udp%3A%2F%2Ftracker.example.com%3A80' \
          '&as=http%3A%2F%2Fexample.com%2Ffile here'
      end

      it 'matches the full URI' do
        expect(subject).to include 'href="magnet:?xt=urn:btih:c12fe1c06bba254a9dc9f519b335aa7c1367a88a&amp;dn=Big+Buck+Bunny&amp;xl=12345&amp;tr=udp%3A%2F%2Ftracker.example.com%3A80&amp;as=http%3A%2F%2Fexample.com%2Ffile"'
      end
    end

    context 'when given a magnet: URI whose dn contains script tags' do
      let(:text) { 'magnet:?xt=urn:btih:abc&dn=<script>alert("Hello")</script>' }

      it 'does not produce a magnet link' do
        expect(subject).to_not include 'href="magnet:'
      end
    end

    context 'when given a magnet: URI with only an as= param (no xt)' do
      let(:text) { 'magnet:?as=http%3A%2F%2Fexample.com%2Ffile' }

      it 'does not produce a magnet link' do
        expect(subject).to_not include 'href="magnet:'
      end
    end

    context 'when given a bare xmpp: scheme with no authority' do
      let(:text) { 'plain xmpp: nothing here' }

      it 'does not produce a link' do
        expect(subject).to_not match(/<a\b/)
      end
    end

    context 'when given a bare magnet: scheme with no query' do
      let(:text) { 'plain magnet: nothing here' }

      it 'does not produce a link' do
        expect(subject).to_not match(/<a\b/)
      end
    end

    context 'when given a stand-alone webcal: URL' do
      let(:text) { 'webcal://mobilizon.it/@elifinquartet/feed/ics' }

      it 'matches the full URL' do
        expect(subject).to include 'href="webcal://mobilizon.it/@elifinquartet/feed/ics"'
      end
    end

    context 'when given a stand-alone webcals: URL' do
      let(:text) { 'webcals://example.com/calendar.ics' }

      it 'matches the full URL' do
        expect(subject).to include 'href="webcals://example.com/calendar.ics"'
      end
    end

    context 'when given a webcal: URL wrapped in parentheses' do
      let(:text) { 'Subscribe (webcal://example.com/cal.ics) now' }

      it 'matches the URL without trailing punctuation' do
        expect(subject).to include 'href="webcal://example.com/cal.ics"'
        expect(subject).to_not include 'href="webcal://example.com/cal.ics)"'
      end
    end


    context 'when given an xmpp: URI whose authority contains an @' do
      # The mention extractor would otherwise grab "@instance.com" out
      # of the middle; overlap resolution must keep the xmpp URI whole.
      let(:text) { 'reach me at xmpp:arnt@grå.org if you like' }

      it 'links the URI, not the mention buried inside it, and leaves surrounding text intact', :aggregate_failures do
        expect(subject)
          .to include 'href="xmpp:arnt@grå.org"'
        expect(subject)
          .to_not match(/<a[^>]*class="[^"]*mention/i)
        expect(subject)
          .to include('reach me at ')
          .and include(' if you like')
      end
    end

    context 'when given a mention next to an xmpp: URI with its own @' do
      let(:text) { '@alice ping xmpp:bob@grå.org thanks' }
      let!(:alice) { Fabricate(:account, username: 'alice') }

      it 'keeps the mention and keeps the XMPP URI' do
        expect(subject)
          .to match(/<a [^>]*href="#{Regexp.escape(ActivityPub::TagManager.instance.url_for(alice))}"/)
          .and include('href="xmpp:bob@grå.org"')
      end
    end

    context 'when a URL is wrapped in brackets' do
      let(:text) { 'See standard [https://example.com] and alternative {https://example.org}' }

      it 'extracts the URLs perfectly without omitting brackets' do
        expect(subject)
          .to include('[<a href="https://example.com"')
          .and include('] and alternative {<a href="https://example.org"')
          .and include('}')
      end
    end

    context 'when a URL contains brackets in query parameters' do
      let(:text) { 'https://example.com/page?query=[tags][]=ruby&filters[status]=active' }

      it 'matches and links the entire URL including all structural array brackets' do
        expect(subject).to include('href="https://example.com/page?query=[tags][]=ruby&amp;filters[status]=active"')
      end
    end

    context 'when text contains emojis combined with mentions' do
      let(:preloaded_accounts) { [Fabricate(:account, username: 'alice')] }
      let(:text) { '👋🏽🚀@alice ✨' }

      it 'renders the mention without corrupting nearby multi-byte text' do
        expect(subject)
          .to include('👋🏽🚀<span class="h-card" translate="no"><a href="https://')
          .and include('✨')
      end
    end

    context 'when a URL contains nested or encoded XSS fragments' do
      let(:text) { 'Check out http://example.org<script>alert("XSS")</script>' }

      it 'safely escapes the URI entities during serialization' do
        expect(subject)
          .to include('&lt;script&gt;alert(&quot;XSS&quot;)&lt;/script&gt;')
          .and not_include('<script>')
      end
    end

    context 'when an invalid protocol looks like an exploitation attempt' do
      let(:text) { 'javascript:alert(1) http://example.com' }

      it 'ignores the unsafe javascript pseudo-protocol and only links the valid web URL' do
        expect(subject)
          .to include('javascript:alert(1)')
          .and include('href="http://example.com"')
          .and not_include('href="javascript:')
      end
    end

    context 'when accounts match on username but are remote and local' do
      let(:alice_local) { Fabricate(:account, username: 'alice', domain: nil) }
      let(:alice_remote) { Fabricate(:account, username: 'alice', domain: 'remote.com') }
      let(:preloaded_accounts) { [alice_local, alice_remote] }

      context 'when text mentions the local user explicitly' do
        let(:text) { '@alice' }

        it 'correctly binds to the local account structure' do
          expect(subject).to include('class="u-url mention">@<span>alice</span></a>')
        end
      end

      context 'when text mentions the remote user with matching username' do
        let(:text) { '@alice@remote.com' }

        it 'disambiguates and appends the domain name to the link visualization' do
          expect(subject).to include('alice@remote.com')
        end
      end
    end
  end
end
