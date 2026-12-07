import { useCallback } from 'react';
import type { FC } from 'react';

import { FormattedMessage } from 'react-intl';

import { directCompose } from '@/mastodon/actions/compose';
import { openModal } from '@/mastodon/actions/modal';
import { useBreakpoint } from '@/mastodon/features/ui/hooks/useBreakpoint';
import { useAccount } from '@/mastodon/hooks/useAccount';
import { useFollowReference } from '@/mastodon/hooks/useFollowReference';
import { getAccountHidden } from '@/mastodon/selectors/accounts';
import { useAppDispatch, useAppSelector } from '@/mastodon/store';

import type { ButtonProps } from '../button';
import { Button } from '../button';
import { CopyIconButton } from '../copy_button';
import { FollowButton } from '../follow_button';

import { AccountMenu } from './menu';
import classes from './styles.module.scss';

interface AccountButtonsProps {
  accountId: string;
  className?: string;
  noShare?: boolean;
  forceMenu?: boolean;
}

export const AccountButtons: FC<AccountButtonsProps> = ({
  accountId,
  className,
  noShare,
  forceMenu,
}) => {
  const hidden = useAppSelector((state) => getAccountHidden(state, accountId));
  const me = useAppSelector((state) => state.meta.get('me') as string);
  const isMobile = useBreakpoint('openable');
  const buttonSize = isMobile ? 'md' : 'sm';

  return (
    <div className={className}>
      {!hidden && (
        <AccountButtonsOther
          accountId={accountId}
          noShare={noShare}
          size={buttonSize}
        />
      )}
      {(accountId !== me || forceMenu) && (
        <AccountMenu accountId={accountId} size={buttonSize} />
      )}
    </div>
  );
};

const AccountButtonsOther: FC<
  Pick<AccountButtonsProps, 'accountId' | 'noShare'> & Pick<ButtonProps, 'size'>
> = ({ accountId, noShare, size = 'sm' }) => {
  const account = useAccount(accountId);
  const relationship = useAppSelector((state) =>
    state.relationships.get(accountId),
  );

  const dispatch = useAppDispatch();

  const sendDirectMessage = useCallback(() => {
    if (account) {
      dispatch(directCompose(account));
    }
  }, [dispatch, account]);

  const confirmUnfollow = useCallback(() => {
    if (account) {
      dispatch(
        openModal({ modalType: 'CONFIRM_UNFOLLOW', modalProps: { account } }),
      );
    }
  }, [dispatch, account]);

  const reference = useFollowReference('profile');

  if (!account) {
    return null;
  }

  const isMovedAndUnfollowedAccount = account.moved && !relationship?.following;
  const isFollowing = relationship?.following;

  return (
    <>
      {!isFollowing && !isMovedAndUnfollowedAccount && (
        <FollowButton
          accountId={accountId}
          className={classes.followButton}
          withUnmute={false}
          size={size}
          labelLength='long'
          reference={reference}
        />
      )}
      {isFollowing && (
        <>
          <Button
            size={size}
            variant='solid'
            color='accent'
            onClick={sendDirectMessage}
            className={classes.followButton}
          >
            <FormattedMessage
              id='account.menu.message'
              defaultMessage='Message'
              description='Message refers to a direct message. For languages where this is confusing, "chat" or "direct message" can be used.'
            />
          </Button>
          <Button size={size} onClick={confirmUnfollow}>
            <FormattedMessage id='account.unfollow' defaultMessage='Unfollow' />
          </Button>
        </>
      )}
      {!noShare && (
        <CopyIconButton value={account.url} size={size}>
          <FormattedMessage
            id='account.copy'
            defaultMessage='Copy link to profile'
          />
        </CopyIconButton>
      )}
    </>
  );
};
