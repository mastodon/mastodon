import {
  uploadComposeFail,
  uploadComposeRequest,
  uploadComposeSuccess,
} from '../actions/compose';
import { composeReducer } from './compose';

describe('composeReducer media uploads', () => {
  test('pending count tracks every file in a batch upload', () => {
    let state = composeReducer(undefined, uploadComposeRequest(4));
    expect(state.get('pending_media_attachments')).toBe(4);

    for (let i = 0; i < 4; i++) {
      state = composeReducer(
        state,
        uploadComposeSuccess({ id: String(i), type: 'image' }, undefined),
      );
    }

    expect(state.get('media_attachments').size).toBe(4);
    expect(state.get('pending_media_attachments')).toBe(0);
  });

  test('pending count defaults to one and decrements on failure', () => {
    let state = composeReducer(undefined, uploadComposeRequest());
    expect(state.get('pending_media_attachments')).toBe(1);

    state = composeReducer(state, uploadComposeFail(new Error('nope')));
    expect(state.get('pending_media_attachments')).toBe(0);
  });
});
