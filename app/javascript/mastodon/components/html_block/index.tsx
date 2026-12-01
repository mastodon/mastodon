import { useCallback } from 'react';

import type { OnElementHandler } from '@/mastodon/utils/html';
import type { PolymorphicProps } from '@/types/polymorphic';

import type { EmojiHTMLProps } from '../emoji/html';
import { EmojiHTML } from '../emoji/html';
import { useElementHandledLink } from '../status/handled_link';

export const HTMLBlock = <As extends React.ElementType = 'div'>({
  onElement: onParentElement,
  hrefToMention,
  hashtagAccountId,
  ...props
}: PolymorphicProps<
  EmojiHTMLProps & Parameters<typeof useElementHandledLink>[0],
  As
>) => {
  const { onElement: onLinkElement } = useElementHandledLink({
    hrefToMention,
    hashtagAccountId,
  });
  const onElement: OnElementHandler = useCallback(
    (...args) => onParentElement?.(...args) ?? onLinkElement(...args),
    [onLinkElement, onParentElement],
  );
  return (
    <EmojiHTML
      {...(props as PolymorphicProps<EmojiHTMLProps, As>)}
      onElement={onElement}
    />
  );
};
