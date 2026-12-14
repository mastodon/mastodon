import { DisplayName } from '@/mastodon/components/display_name';
import type { AccountShapeFull } from '@/mastodon/models/account';

import classes from './styles.module.scss';

export const TimelineAccount: React.FC<{ account: AccountShapeFull }> = ({
  account,
}) => {
  return (
    <header className={classes.account}>
      <DisplayName account={account} />

      <a
        className={classes.overlay}
        href={`/@${account.acct}`}
        target='_blank'
        rel='noopener'
        aria-label=''
      />
    </header>
  );
};
