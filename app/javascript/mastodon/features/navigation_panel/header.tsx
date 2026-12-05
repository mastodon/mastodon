import { useCallback, useEffect, useRef } from 'react';

import { FormattedMessage } from 'react-intl';

import classNames from 'classnames';
import { Link } from 'react-router-dom';

import {
  CaretLineLeftIcon,
  CaretLineRightIcon,
  PenNibIcon,
} from '@phosphor-icons/react';

import { Button, IconButton } from '@/mastodon/components/button';
import { IconLogo } from '@/mastodon/components/logo';
import { useIdentity } from '@/mastodon/identity_context';
import { customAppIcon, domain, title } from '@/mastodon/initial_state';
import { openNewComposer } from '@/mastodon/reducers/slices/composer';
import { closeMobileMenu } from '@/mastodon/reducers/slices/navigation';
import { useAppDispatch } from '@/mastodon/store';

import { getNavigationSkipLinkId } from '../ui/components/skip_links';

import classes from './header.module.scss';
import { MiniNav } from './mini_nav';

export const NavigationHeader: React.FC<{
  siteName?: string;
  multiColumn?: boolean;
  isStuck: boolean;
  mode: 'slide-out' | 'static';
  onToggleCollapsed?: () => void;
  shouldFocusToggleButtonRef?: React.RefObject<boolean>;
}> = ({
  siteName,
  multiColumn,
  isStuck,
  mode,
  onToggleCollapsed,
  shouldFocusToggleButtonRef,
}) => {
  const { signedIn } = useIdentity();
  const dispatch = useAppDispatch();

  const openComposer = useCallback(() => {
    dispatch(closeMobileMenu());
    dispatch(openNewComposer({ type: 'post' }));
  }, [dispatch]);

  const toggleButtonRef = useRef<HTMLButtonElement>(null);
  useEffect(() => {
    if (shouldFocusToggleButtonRef?.current) {
      toggleButtonRef.current?.focus();
      shouldFocusToggleButtonRef.current = false;
    }
  }, [shouldFocusToggleButtonRef]);

  return (
    <header className={classes.root} data-stuck={isStuck}>
      <div className={classes.logoLockupWrapper}>
        <LogoLockup siteName={siteName} />
        {signedIn && mode === 'static' && (
          <IconButton
            icon={multiColumn ? CaretLineLeftIcon : CaretLineRightIcon}
            size='sm'
            tooltipPlacement='bottom'
            onClick={onToggleCollapsed}
            className='rtl-flip'
            ref={toggleButtonRef}
          >
            <FormattedMessage
              id='navigation_bar.minimize'
              defaultMessage='Minimize Menu'
            />
          </IconButton>
        )}
      </div>

      {signedIn && mode === 'static' && (
        <>
          <MiniNav />

          <Button
            leadingIcon={PenNibIcon}
            onClick={openComposer}
            variant='solid'
            color='accent'
            size='md'
            className={classes.newPostButton}
          >
            <FormattedMessage id='tabs_bar.publish' defaultMessage='New Post' />
          </Button>
        </>
      )}
    </header>
  );
};

export const LogoLockup: React.FC<{
  siteName?: string;
  className?: string;
}> = ({ siteName, className }) => {
  return (
    <Link
      to='/'
      className={classNames(classes.lockupLink, className)}
      id={getNavigationSkipLinkId()}
    >
      {customAppIcon && (
        <img src={customAppIcon} alt='' className={classes.lockupIcon} />
      )}
      <span className={classes.lockupContent}>
        <span className={classes.lockupName}>
          {siteName ?? title ?? domain}
        </span>
        <span className={classes.lockupPoweredBy}>
          <FormattedMessage
            id='navigation_bar.powered_by_mastodon'
            defaultMessage='powered by {logo}Mastodon'
            values={{
              logo: <IconLogo role='presentation' />,
            }}
          />
        </span>
      </span>
    </Link>
  );
};
