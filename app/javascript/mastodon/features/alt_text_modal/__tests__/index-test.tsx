// app/javascript/mastodon/features/alt_text_modal/__tests__/index-test.tsx

import { IntlProvider } from 'react-intl';

import { List, Map } from 'immutable';

import { fireEvent, render, waitFor } from '@testing-library/react';
import { vi } from 'vitest';

import { FocusTargetProvider } from '@/mastodon/components/navigation_focus_target';
import { Router } from '@/mastodon/components/router';
import type { RootState } from 'mastodon/store';
import { useAppSelector } from 'mastodon/store';

import { AltTextModal } from '../index';

const createWorker = vi.hoisted(() => vi.fn());
vi.mock('tesseract.js', () => ({ createWorker }));

vi.mock('mastodon/store', () => ({
  useAppSelector: vi.fn(),
  useAppDispatch: () => vi.fn(),
}));

describe('<AltTextModal />', () => {
  const mediaId = '123';
  const handleClose = vi.fn();

  beforeEach(() => {
    vi.clearAllMocks();
  });

  const renderComponent = (
    attachment: { type: 'image' | 'video'; unattached?: boolean },
    language: string | null = 'en',
  ) => {
    const state = {
      compose: Map({
        language,
        media_attachments: List([
          Map({
            id: mediaId,
            meta: Map({ focus: Map({ x: 0, y: 0 }) }),
            ...attachment,
          }),
        ]),
      }),
      accounts: Map(),
    } as unknown as RootState;
    vi.mocked(useAppSelector).mockImplementation((selector) => selector(state));

    return render(
      <Router>
        <FocusTargetProvider>
          <IntlProvider locale='en' messages={{}}>
            <AltTextModal mediaId={mediaId} onClose={handleClose} />
          </IntlProvider>
        </FocusTargetProvider>
      </Router>,
    );
  };

  it.each([
    ['de', 'deu'],
    ['pt-BR', 'por'],
    ['zh-TW', 'chi_tra'],
    ['zh-CN', 'chi_sim'],
    ['sr-Latn', 'srp_latn'],
    ['mn', 'mon'],
    ['mn-Mong', 'eng'],
    ['ms', 'msa'],
    ['ms-Arab', 'eng'],
    ['en', 'eng'],
    ['tok', 'eng'],
    [null, 'eng'],
  ])('uses the OCR model for post language %s', async (language, model) => {
    createWorker.mockRejectedValue(new Error('Stop after model selection'));

    const { getByRole } = renderComponent({ type: 'image' }, language);
    fireEvent.click(getByRole('button', { name: 'Add text from image' }));

    await waitFor(() => {
      expect(createWorker).toHaveBeenCalledWith(
        model,
        1,
        expect.objectContaining({ langPath: '/ocr/lang-data' }),
      );
    });
  });

  it('renders thumbnail upload button when video is unattached', () => {
    const { container } = renderComponent({ type: 'video', unattached: true });

    const uploadInput = container.querySelector('#upload-modal__thumbnail');
    expect(uploadInput).not.toBeNull();
  });

  it('hides thumbnail upload button when video is attached', () => {
    const { container } = renderComponent({ type: 'video', unattached: false });

    const uploadInput = container.querySelector('#upload-modal__thumbnail');
    expect(uploadInput).toBeNull();
  });
});
