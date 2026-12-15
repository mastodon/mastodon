import {
  useContext,
  useEffectEvent,
  useId,
  useLayoutEffect,
  useRef,
} from 'react';

import {
  addToScrollLockStack,
  removeFromScrollLockStack,
} from '@/mastodon/reducers/slices/scrollLockStack';
import {
  createAppSelector,
  useAppDispatch,
  useAppSelector,
} from 'mastodon/store';

import { ScrollBehaviorContext } from '../containers/scroll_container/scroll_context';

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
  const scrollBehaviorContext = useContext(ScrollBehaviorContext);

  const getCurrentScrollBehavior = useEffectEvent(
    () => scrollBehaviorContext?.scrollBehavior,
  );

  useLayoutEffect(() => {
    const pageContent = document.querySelector('[data-content-root]');
    if (!pageContent) return;

    if (shouldLockBodyScroll) {
      const originalScrollPos = document.documentElement.scrollTop;
      originalScrollPosRef.current = originalScrollPos;

      getCurrentScrollBehavior()?.startIgnoringScrollEvents();
      document.documentElement.classList.add('has-modal');
      pageContent.scrollTop = originalScrollPos;
    } else {
      document.documentElement.classList.remove('has-modal');

      if (originalScrollPosRef.current !== null) {
        document.documentElement.scrollTop = originalScrollPosRef.current;
        originalScrollPosRef.current = null;
      }
      pageContent.scrollTop = 0;
      getCurrentScrollBehavior()?.stopIgnoringScrollEvents();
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
