import type { ShouldUpdateScroll } from 'scroll-behavior';

import { getShouldLockBodyScroll } from '@/mastodon/hooks/useBodyScrollLock';
import { store } from '@/mastodon/store';
import type { MastodonLocation } from 'mastodon/components/router';

export type ShouldUpdateScrollFn = ShouldUpdateScroll<MastodonLocation>;

/**
 * ScrollBehavior will automatically scroll to the top on navigations
 * or restore saved scroll positions, but on some location changes we
 * need to prevent this.
 */

export const defaultShouldUpdateScroll: ShouldUpdateScrollFn = () => {
  const shouldUpdateScroll = !getShouldLockBodyScroll(store.getState());

  return shouldUpdateScroll;
};
