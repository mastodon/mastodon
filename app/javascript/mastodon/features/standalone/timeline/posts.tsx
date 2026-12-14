import { useEffect } from 'react';

import { expandTimelineByParams } from '@/mastodon/actions/timelines_typed';
import { LoadingIndicator } from '@/mastodon/components/loading_indicator';
import { Status } from '@/mastodon/components/status';
import { statusLink } from '@/mastodon/components/status/utils';
import type { AccountShapeFull } from '@/mastodon/models/account';
import { selectTimelineByParams } from '@/mastodon/selectors/timelines';
import { useAppDispatch, useAppSelector } from '@/mastodon/store';

import classes from './styles.module.scss';

export const TimelinePosts: React.FC<{
  account: AccountShapeFull;
  numPosts: number;
}> = ({ account, numPosts }) => {
  const accountId = account.id;
  const timeline = useAppSelector((state) =>
    selectTimelineByParams(state, { type: 'account', userId: accountId }),
  );

  const dispatch = useAppDispatch();
  useEffect(() => {
    void dispatch(
      expandTimelineByParams({ type: 'account', userId: accountId }),
    );
  }, [accountId, dispatch]);

  if (!timeline || timeline.isLoading) {
    return <LoadingIndicator />;
  }

  return (
    <div className={classes.posts}>
      {timeline.items.slice(0, numPosts).map((id) => (
        <div key={id} className={classes.post}>
          <Status id={id} showActions={false} />
          <a
            className={classes.overlay}
            href={statusLink({ account, id })}
            target='_blank'
            rel='noopener'
            aria-label=''
          />
        </div>
      ))}
    </div>
  );
};
