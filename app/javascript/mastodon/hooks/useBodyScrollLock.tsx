import { useId, useLayoutEffect, useRef } from 'react';

import {
  addToScrollLockStack,
  removeFromScrollLockStack,
} from '@/mastodon/reducers/slices/scrollLockStack';
import {
  createAppSelector,
  useAppDispatch,
  useAppSelector,
} from 'mastodon/store';

export const getShouldLockBodyScroll = createAppSelector(
  [
    (state) => state.scrollLockStack.stack.length > 0,
    (state) => state.navigation.isMobileMenuOpen,
    (state) => state.modal.get('stack').size > 0,
  ],
  (
    hasScrollLockStackItems: boolean,
    isMobileMenuOpen: boolean,
    isModalOpen: boolean,
  ) => hasScrollLockStackItems || isMobileMenuOpen || isModalOpen,
);

/**
 * This component locks page scrolling when `getShouldLockBodyScroll` returns true.
 * Should only be used once per app.
 */

export const BodyScrollLock: React.FC = () => {
  const shouldLockBodyScroll = useAppSelector(getShouldLockBodyScroll);
  const originalScrollPosRef = useRef<number>(null);

  useLayoutEffect(() => {
    const pageContent = document.querySelector('[data-content-root]');

    if (shouldLockBodyScroll) {
      const originalScrollPos = document.documentElement.scrollTop;
      originalScrollPosRef.current = originalScrollPos;

      document.documentElement.classList.add('has-modal');
      if (pageContent) {
        pageContent.scrollTop = originalScrollPos;
      }
    } else {
      document.documentElement.classList.remove('has-modal');

      if (originalScrollPosRef.current) {
        document.documentElement.scrollTop = originalScrollPosRef.current;
        originalScrollPosRef.current = null;
      }
      if (pageContent) {
        pageContent.scrollTop = 0;
      }
    }
  }, [shouldLockBodyScroll]);

  return null;
};

/**
 * Utility hook for engaging the body scroll lock for a component
 * on mount & disabling it on unmount.
 */
export function useBodyScrollLock(active = true) {
  const dispatch = useAppDispatch();
  const id = useId();

  useLayoutEffect(() => {
    if (active) {
      dispatch(addToScrollLockStack(id));
    } else {
      dispatch(removeFromScrollLockStack(id));
    }

    return () => {
      dispatch(removeFromScrollLockStack(id));
    };
  }, [id, dispatch, active]);
}
