import { useEffect } from 'react';

import { expandTimelineByParams } from '@/mastodon/actions/timelines_typed';
import { LoadingIndicator } from '@/mastodon/components/loading_indicator';
import { Status } from '@/mastodon/components/status';
import { selectTimelineByParams } from '@/mastodon/selectors/timelines';
import { useAppDispatch, useAppSelector } from '@/mastodon/store';

import classes from './styles.module.scss';

export const TimelinePosts: React.FC<{
  accountId: string;
  numPosts: number;
}> = ({ accountId, numPosts }) => {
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
      {timeline.items.slice(0, numPosts).map((value) => (
        <Status id={value} key={value} />
      ))}
    </div>
  );
};
