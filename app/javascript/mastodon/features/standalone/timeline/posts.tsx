import { useEffect } from 'react';

import { expandTimelineByParams } from '@/mastodon/actions/timelines_typed';
import { LoadingIndicator } from '@/mastodon/components/loading_indicator';
import { Status } from '@/mastodon/components/status';
import { statusLink } from '@/mastodon/components/status/utils';
import type { AccountShapeFull } from '@/mastodon/models/account';
import { selectTimelineByParams } from '@/mastodon/selectors/timelines';
import {
  createAppSelector,
  useAppDispatch,
  useAppSelector,
} from '@/mastodon/store';

import classes from './styles.module.scss';

const selectTimeline = createAppSelector(
  [
    (state, accountId: string) =>
      selectTimelineByParams(state, { type: 'account', userId: accountId }),
    (state) => state.statuses,
    (_state, _accountId, numPosts: number) => numPosts,
  ],
  (timeline, statuses, numPosts) => ({
    isLoading: timeline?.isLoading ?? true,
    items:
      timeline?.items
        .filter(
          (id) =>
            // Normal viewers won't see non-public posts, but logged in users may see public posts.
            statuses.getIn([id, 'visibility']) === 'public' &&
            !statuses.getIn([id, 'spoiler_text']),
        )
        .slice(0, numPosts)
        .toArray() ?? [],
  }),
);

export const TimelinePosts: React.FC<{
  account: AccountShapeFull;
  numPosts: number;
}> = ({ account, numPosts }) => {
  const accountId = account.id;
  const timeline = useAppSelector((state) =>
    selectTimeline(state, accountId, numPosts),
  );

  const dispatch = useAppDispatch();
  useEffect(() => {
    void dispatch(
      // Use maximum number of posts in order to ensure we have enough to filter.
      expandTimelineByParams({ type: 'account', userId: accountId, limit: 40 }),
    );
  }, [accountId, dispatch]);

  if (timeline.isLoading) {
    return <LoadingIndicator />;
  }

  return (
    <div className={classes.posts}>
      {timeline.items.map((id) => (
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
