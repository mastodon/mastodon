import type { AccountShape } from '@/mastodon/models/account';
import type { AccountStatusShape } from '@/mastodon/models/status';

import { FOCUS_TARGET } from '../navigation_focus_target';
import type { MastodonLocationDescriptor } from '../router';

import type { StatusImageAttachmentJSON } from './types';

export function statusLink({
  account,
  id,
}: Pick<AccountStatusShape, 'account' | 'id'>) {
  return {
    pathname: `/@${account.acct}/${id}`,
    state: {
      focusTarget: FOCUS_TARGET.POST,
      reference: 'status',
    },
  } satisfies MastodonLocationDescriptor;
}

export function accountStatusLinkProps(
  account: Pick<AccountShape, 'acct' | 'id'>,
) {
  return {
    to: {
      pathname: `/@${account.acct}`,
      state: { reference: 'status' },
    },
    title: `@${account.acct}`,
    'data-id': account.id,
    'data-hover-card-account': account.id,
    'data-hover-card-reference': 'status',
  };
}

export function attachmentAspectRatio(
  attachment?: Pick<StatusImageAttachmentJSON, 'meta'>,
) {
  const width = attachment?.meta?.original?.width;
  const height = attachment?.meta?.original?.height;

  if (!width || !height) {
    return undefined;
  }

  return `${width} / ${height}`;
}
