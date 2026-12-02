import { removeHashtags } from './url_regex';

describe('removeHashtags', () => {
  test('passes text without hashtags through unchanged', () => {
    expect(removeHashtags('hello world')).toBe('hello world');
    expect(removeHashtags('こんにちは世界')).toBe('こんにちは世界');
  });

  test('removes a hashtag at the end of the text', () => {
    expect(removeHashtags('Bonjour tout le monde #cuisine')).toBe(
      'Bonjour tout le monde ',
    );
  });

  test('removes hashtags in the middle of the text', () => {
    expect(removeHashtags('Hello #world and #Foo_bar friends')).toBe(
      'Hello  and  friends',
    );
  });

  test('removes a hashtag at the start of the text', () => {
    expect(removeHashtags('#hello world')).toBe(' world');
  });

  test('removes hashtags using the fullwidth hash sign and non-latin scripts', () => {
    expect(removeHashtags('こんにちは ＃日本語 #русский')).toBe('こんにちは  ');
  });

  test('keeps hash signs that are not hashtags', () => {
    const text = 'issue #123 and a#b and https://example.com/#top';
    expect(removeHashtags(text)).toBe(text);
  });
});
