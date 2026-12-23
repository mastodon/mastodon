import { mediaAttachmentFactoryAPI } from '@/testing/factories';

import { computeHashtagBarForStatus } from './hashtag_utils';

function createStatus(
  content: string,
  hashtags: string[],
  hasMedia = false,
  spoilerText?: string,
) {
  return {
    tags: hashtags.map((name) => ({
      name,
      url: `https://example.com/tag/${name}`,
    })),
    contentHtml: content,
    media_attachments: hasMedia
      ? [{ ...mediaAttachmentFactoryAPI(), remote_url: null }]
      : [],
    spoiler_text: spoilerText,
  };
}

describe('computeHashtagBarForStatus', () => {
  it('does nothing when there are no tags', () => {
    const status = createStatus('<p>Simple text</p>', []);

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(`"<p>Simple text</p>"`);
  });

  it('displays out of band hashtags in the bar', () => {
    const status = createStatus(
      '<p>Simple text <a href="test">#hashtag</a></p>',
      ['hashtag', 'test'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual(['test']);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p>Simple text <a href="test">#hashtag</a></p>"`,
    );
  });

  it('does not truncate the contents when the last child is a text node', () => {
    const status = createStatus(
      'this is a #<a class="zrl" href="https://example.com/search?tag=test">test</a>. Some more text',
      ['test'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"this is a #<a class="zrl" href="https://example.com/search?tag=test">test</a>. Some more text"`,
    );
  });

  it('extract tags from the last line', () => {
    const status = createStatus(
      '<p>Simple text</p><p><a href="test">#hashtag</a></p>',
      ['hashtag'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual(['hashtag']);
    expect(statusContent).toMatchInlineSnapshot(`"<p>Simple text</p>"`);
  });

  it('does not include tags from content', () => {
    const status = createStatus(
      '<p>Simple text with a <a href="test">#hashtag</a></p><p><a href="test">#hashtag</a></p>',
      ['hashtag'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p>Simple text with a <a href="test">#hashtag</a></p>"`,
    );
  });

  it('works with one line status and hashtags', () => {
    const status = createStatus(
      '<p><a href="test">#test</a>. And another <a href="test">#hashtag</a></p>',
      ['hashtag', 'test'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p><a href="test">#test</a>. And another <a href="test">#hashtag</a></p>"`,
    );
  });

  it('de-duplicate accentuated characters with case differences', () => {
    const status = createStatus(
      '<p>Text</p><p><a href="test">#éaa</a> <a href="test">#Éaa</a></p>',
      ['éaa'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual(['Éaa']);
    expect(statusContent).toMatchInlineSnapshot(`"<p>Text</p>"`);
  });

  it('handles server-side normalized tags with accentuated characters', () => {
    const status = createStatus(
      '<p>Text</p><p><a href="test">#éaa</a> <a href="test">#Éaa</a></p>',
      ['eaa'], // The server may normalize the hashtags in the `tags` attribute
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual(['Éaa']);
    expect(statusContent).toMatchInlineSnapshot(`"<p>Text</p>"`);
  });

  it('does not display in bar a hashtag in content with a case difference', () => {
    const status = createStatus(
      '<p>Text <a href="test">#Éaa</a></p><p><a href="test">#éaa</a></p>',
      ['éaa'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p>Text <a href="test">#Éaa</a></p>"`,
    );
  });

  it('does not modify a status with a line of hashtags only', () => {
    const status = createStatus(
      '<p><a href="test">#test</a>  <a href="test">#hashtag</a></p>',
      ['test', 'hashtag'],
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p><a href="test">#test</a>  <a href="test">#hashtag</a></p>"`,
    );
  });

  it('does not put the hashtags in the bar if a status content has hashtags in the only line and has a media', () => {
    const status = createStatus(
      '<p>This is my content! <a href="test">#hashtag</a></p>',
      ['hashtag'],
      true,
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p>This is my content! <a href="test">#hashtag</a></p>"`,
    );
  });

  it('puts the hashtags in the bar if a status content is only hashtags and has a media', () => {
    const status = createStatus(
      '<p><a href="test">#test</a>  <a href="test">#hashtag</a></p>',
      ['test', 'hashtag'],
      true,
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual(['test', 'hashtag']);
    expect(statusContent).toMatchInlineSnapshot(`""`);
  });

  it('does not use the hashtag bar if the status content is only hashtags, has a CW and a media', () => {
    const status = createStatus(
      '<p><a href="test">#test</a>  <a href="test">#hashtag</a></p>',
      ['test', 'hashtag'],
      true,
      'My CW text',
    );

    const { hashtagsInBar, statusContent } = computeHashtagBarForStatus(status);

    expect(hashtagsInBar).toEqual([]);
    expect(statusContent).toMatchInlineSnapshot(
      `"<p><a href="test">#test</a>  <a href="test">#hashtag</a></p>"`,
    );
  });

  describe('when the content has no paragraphs', () => {
    const tag = (name: string) => `<a href="test">#${name}</a>`;

    it.each([
      ['a blank line', '<br>\n<br>\n'],
      ['a single line break', '<br>\n'],
    ])('extracts all tags from the last line after %s', (_, separator) => {
      const status = createStatus(
        `Simple<br>\ntext${separator}${tag('one')} ${tag('two')} ${tag('three')}`,
        ['one', 'two', 'three'],
        true,
      );

      const { hashtagsInBar, statusContent } =
        computeHashtagBarForStatus(status);

      expect(hashtagsInBar).toEqual(['one', 'two', 'three']);
      expect(statusContent).toBe('Simple<br>\ntext');
    });

    it('extracts tags when there is a CW and other content', () => {
      const status = createStatus(
        `Text<br>\n${tag('one')} ${tag('two')}`,
        ['one', 'two'],
        true,
        'My CW text',
      );

      const { hashtagsInBar, statusContent } =
        computeHashtagBarForStatus(status);

      expect(hashtagsInBar).toEqual(['one', 'two']);
      expect(statusContent).toBe('Text');
    });

    it('extracts tags when the content is only hashtags and has a media', () => {
      const status = createStatus(
        `${tag('one')} ${tag('two')}`,
        ['one', 'two'],
        true,
      );

      const { hashtagsInBar, statusContent } =
        computeHashtagBarForStatus(status);

      expect(hashtagsInBar).toEqual(['one', 'two']);
      expect(statusContent).toBe('');
    });

    it.each([
      [
        'hashtags are followed by text',
        `Text<br>\n${tag('one')} ${tag('two')}<br>\nMore text`,
      ],
      [
        'hashtags are followed by text ending with a link',
        `Text<br>\n${tag('one')} ${tag('two')}<br>\nMore <a href="test">text</a>`,
      ],
      [
        'the last line is text ending with a hashtag',
        `Text ${tag('one')}<br>\nMore text ${tag('two')}`,
      ],
      [
        'the last line has formatted text before a hashtag',
        `Text ${tag('one')}<br>\n<strong>More</strong> ${tag('two')}`,
      ],
    ])('does not change the content when %s', (_, content) => {
      const status = createStatus(content, ['one', 'two'], true);

      const { hashtagsInBar, statusContent } =
        computeHashtagBarForStatus(status);

      expect(hashtagsInBar).toEqual([]);
      expect(statusContent).toBe(content);
    });
  });
});
