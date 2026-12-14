import { useEffect } from 'react';

import classNames from 'classnames';

import { Provider } from 'react-redux';

import { hydrateStore } from '@/mastodon/actions/store';
import { LoadingIndicator } from '@/mastodon/components/loading_indicator';
import { FocusTargetProvider } from '@/mastodon/components/navigation_focus_target';
import { Router } from '@/mastodon/components/router';
import { usePlainAccount } from '@/mastodon/hooks/useAccount';
import { useRenderSignal } from '@/mastodon/hooks/useRenderSignal';
import { initialState } from '@/mastodon/initial_state';
import { IntlProvider } from '@/mastodon/locales';
import { store } from '@/mastodon/store';

import { TimelineAccount } from './account';
import { TimelinePosts } from './posts';
import classes from './styles.module.scss';

const Embed: React.FC<{
  id: string;
  showAccount: boolean;
  numPosts: number;
}> = ({ id, showAccount, numPosts }) => {
  const account = usePlainAccount(id);
  const dispatchRenderSignal = useRenderSignal();

  if (!account) {
    return <LoadingIndicator />;
  }

  // This allows us to calculate the correct page height for embeds
  dispatchRenderSignal();

  return (
    <div
      className={classNames(classes.root, !showAccount && classes.noAccount)}
    >
      {showAccount && <TimelineAccount account={account} />}
      <TimelinePosts account={account} numPosts={numPosts} />
    </div>
  );
};

export const EmbedRoot: React.FC<{
  id: string;
  show_account?: boolean;
  num_posts?: number;
}> = ({ id, show_account: showAccount = true, num_posts: numPosts = 5 }) => {
  useEffect(() => {
    if (initialState) {
      store.dispatch(hydrateStore(initialState));
    }
  }, []);

  return (
    <IntlProvider>
      <Provider store={store}>
        <Router>
          <FocusTargetProvider>
            <Embed id={id} showAccount={showAccount} numPosts={numPosts} />
          </FocusTargetProvider>
        </Router>
      </Provider>
    </IntlProvider>
  );
};
