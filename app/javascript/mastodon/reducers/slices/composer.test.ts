import { store } from '../../store';

import { clearComposerFocusRequest, minimizeComposerToggle } from './composer';

test('toggling the composer requests focus only when opening or restoring it', () => {
  expect(store.getState().composer.displayState).toBe('hidden');

  store.dispatch(minimizeComposerToggle());
  expect(store.getState().composer.displayState).toBe('showing');
  expect(store.getState().composer.pendingFocus).toEqual({ selection: null });

  store.dispatch(clearComposerFocusRequest());
  store.dispatch(minimizeComposerToggle());
  expect(store.getState().composer.displayState).toBe('minimized');
  expect(store.getState().composer.pendingFocus).toBeNull();

  store.dispatch(minimizeComposerToggle());
  expect(store.getState().composer.displayState).toBe('showing');
  expect(store.getState().composer.pendingFocus).toEqual({ selection: null });
});
