import { useEffect, useEffectEvent, useId } from 'react';

import { useHistory } from 'react-router';

import type { LocationState } from '@/mastodon/components/router';
import { IGNORE_FOCUS_ON_OPEN } from '@/mastodon/reducers/modal';

/**
 * Hook to allow closing dialogs or overlays using the browser back button
 * if they don't naturally have their own URL/history entry.
 * When active, the hook adds a new history entry setting a `mastodonModalKey`,
 * and calls the passed `onClose` handler when navigating back.
 *
 * This leads to pollution of the browser history with
 * "meaningless" modal key entries and in the future we should
 * implement the new CloseWatcher API for this functionality instead.
 */
export function useCloseOnHistoryBack(
  onClose: () => void,
  {
    active = true,
    ignoreFocus = false,
  }: {
    active?: boolean;
    ignoreFocus?: boolean | typeof IGNORE_FOCUS_ON_OPEN;
  } = {},
) {
  const modalKey = useId();
  const history = useHistory<LocationState>();
  const close = useEffectEvent(onClose);
  const getFocusTarget = useEffectEvent(
    () => ignoreFocus !== IGNORE_FOCUS_ON_OPEN,
  );

  useEffect(() => {
    if (!active) {
      return;
    }

    const { pathname, search, hash, state } = history.location;
    const previousModalKey = state?.mastodonModalKey;

    let shouldNavigateBackOnUnmount = false;
    if (previousModalKey !== modalKey) {
      history.push(
        { pathname, search, hash },
        {
          ...state,
          focusTarget: getFocusTarget(),
          mastodonModalKey: modalKey,
        },
      );
      shouldNavigateBackOnUnmount = true;
    }

    const unlisten = history.listen((newLocation, action) => {
      // If any other navigation occurs while this hook is active, we disable the
      // `history.goBack()` call in the effect cleanup to prevent it from undoing
      // that new navigation.
      // When this happens, a superfluous history entry is left behind.
      shouldNavigateBackOnUnmount = false;
      if (
        action === 'POP' &&
        newLocation.state?.mastodonModalKey !== modalKey
      ) {
        close();
      }
    });

    return () => {
      unlisten();

      if (modalKey === previousModalKey && shouldNavigateBackOnUnmount) {
        history.goBack();
      }
    };
  }, [history, modalKey, active]);
}
