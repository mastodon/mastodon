import { FormattedMessage } from 'react-intl';

import { Avatar } from '@/mastodon/components/avatar';
import { DisplayName } from '@/mastodon/components/display_name';
import { Icon } from '@/mastodon/components/icon';
import { IconLogo } from '@/mastodon/components/logo';
import { domain } from '@/mastodon/initial_state';
import type { AccountShapeFull } from '@/mastodon/models/account';

import classes from './styles.module.scss';

export const TimelineAccount: React.FC<{ account: AccountShapeFull }> = ({
  account,
}) => {
  return (
    <header className={classes.account}>
      <a
        className={classes.overlay}
        href={`/@${account.acct}`}
        target='_blank'
        rel='noopener'
        aria-label=''
      />

      <div className={classes.accountContents}>
        <Avatar account={account} />

        <div className={classes.nameWrapper}>
          <FormattedMessage
            id='embed_timeline.account'
            defaultMessage='Latest posts by {accountName}'
            values={{
              accountName: <DisplayName account={account} variant='noDomain' />,
            }}
          />

          <span className={classes.handle}>
            @{account.acct}@{domain}
          </span>
        </div>

        <Icon icon={IconLogo} className={classes.logo} />
      </div>
    </header>
  );
};
