import { defineMessages, FormattedMessage, useIntl } from 'react-intl';

import {
  RssSimpleIcon,
  BookmarkSimpleIcon,
  PlusIcon,
  InfoIcon,
  GavelIcon,
  ShieldStarIcon,
  CompassIcon,
  MagnifyingGlassIcon,
  UserPlusIcon,
} from '@phosphor-icons/react';

import { Callout } from '@/mastodon/components/callout/redesign';
import { FOCUS_TARGET } from '@/mastodon/components/navigation_focus_target';
import { useScrollSensor } from '@/mastodon/hooks/useScrollSensor';
import { useIdentity } from '@/mastodon/identity_context';
import { disabledAccountId, trendsEnabled } from '@/mastodon/initial_state';
import { transientSingleColumn } from '@/mastodon/is_mobile';
import {
  canManageReports,
  canViewAdminDashboard,
} from '@/mastodon/permissions';
import { invokeVirtualIosKeyboard } from '@/mastodon/utils/invoke_virtual_ios_keyboard';

import { CollapsedNavigationPanel } from './collapsed';
import { FooterLinks } from './footer_links';
import { NavigationHeader } from './header';
import {
  useCustomFeeds,
  useFollowedHashtags,
  useFollowRequestsCount,
  usePublicFeedsLink,
} from './hooks';
import { ListSection } from './list_section';
import { DisabledAccountBanner, LoggedOutInfo } from './logged_out_info';
import { NavigationLink } from './navigation_link';
import classes from './styles.module.scss';

const messages = defineMessages({
  main: {
    id: 'navigation_bar.main',
    defaultMessage: 'Main',
    description:
      'Label for the main navigation; should not contain the word "navigation".',
  },
});

const MAX_HASHTAG_COUNT = 5;

interface NavigationPanelProps {
  siteName?: string;
  /**
   * In 'slide-out' mode (used on mobile), some menu items
   * are hidden and the design is tweaked slightly
   */
  mode?: 'static' | 'slide-out';
  multiColumn?: boolean;
  collapsed?: boolean;
  onToggleCollapsed?: () => void;
  shouldFocusToggleButtonRef?: React.RefObject<boolean>;
}

export const NavigationPanel: React.FC<NavigationPanelProps> = (props) => {
  const {
    mode = 'static',
    multiColumn,
    collapsed,
    onToggleCollapsed,
    shouldFocusToggleButtonRef,
  } = props;

  if (mode === 'static' && collapsed) {
    return (
      <CollapsedNavigationPanel
        multiColumn={multiColumn}
        onToggleCollapsed={onToggleCollapsed}
        shouldFocusToggleButtonRef={shouldFocusToggleButtonRef}
      />
    );
  } else {
    return <ExpandedNavigationPanel {...props} />;
  }
};

const ExpandedNavigationPanel: React.FC<NavigationPanelProps> = ({
  siteName,
  mode = 'static',
  multiColumn,
  onToggleCollapsed,
  shouldFocusToggleButtonRef,
}) => {
  const intl = useIntl();
  const { signedIn, permissions } = useIdentity();

  const isManager = canManageReports(permissions);
  const isAdmin = canViewAdminDashboard(permissions);
  const followRequestsCount = useFollowRequestsCount({ fetch: signedIn });

  const { customFeeds } = useCustomFeeds();
  const { followedHashtags } = useFollowedHashtags();

  const { sensor: topSensor, isInViewport: isScrolledToTop } = useScrollSensor({
    placement: 'top',
    tolerance: 2,
  });
  const { sensor: bottomSensor, isInViewport: isScrolledToBottom } =
    useScrollSensor({
      placement: 'bottom',
    });

  const explore = trendsEnabled ? (
    <NavigationLink to='/explore' icon={CompassIcon}>
      <FormattedMessage id='tabs_bar.explore' defaultMessage='Explore' />
    </NavigationLink>
  ) : null;

  const publicFeedsLink = usePublicFeedsLink();
  const publicFeeds = publicFeedsLink && (
    <NavigationLink
      to={publicFeedsLink.link}
      icon={publicFeedsLink.icon}
      isActive={publicFeedsLink.isActive}
    >
      {publicFeedsLink.label}
    </NavigationLink>
  );

  return (
    <nav
      className={classes.root}
      data-mode={mode}
      data-scrollable={!isScrolledToTop || !isScrolledToBottom}
      aria-label={intl.formatMessage(messages.main)}
    >
      {topSensor}
      <NavigationHeader
        multiColumn={multiColumn}
        siteName={siteName}
        isStuck={!isScrolledToTop}
        onToggleCollapsed={onToggleCollapsed}
        shouldFocusToggleButtonRef={shouldFocusToggleButtonRef}
        mode={mode}
      />
      {signedIn && (
        <>
          {transientSingleColumn && <TransientSingleColumnCallout />}
          <ul className={classes.list}>
            {explore}
            {publicFeeds}
            <NavigationLink to='/bookmarks' icon={BookmarkSimpleIcon}>
              <FormattedMessage
                id='navigation_bar.saved_posts'
                defaultMessage='Saved Posts'
              />
            </NavigationLink>
            {followRequestsCount > 0 && (
              <NavigationLink
                to='/follow_requests'
                icon={UserPlusIcon}
                badgeCount={followRequestsCount}
              >
                <FormattedMessage
                  id='navigation_bar.follow_requests'
                  defaultMessage='Follow Requests'
                />
              </NavigationLink>
            )}

            <ListSection
              id='custom-feeds'
              title={
                <FormattedMessage
                  id='tabs_bar.custom_feeds'
                  defaultMessage='Custom Feeds'
                />
              }
            >
              <NavigationLink key='new' to='/lists/new' icon={PlusIcon}>
                <FormattedMessage
                  id='tabs_bar.create_custom_feed'
                  defaultMessage='Create Feed'
                />
              </NavigationLink>
              {customFeeds.map((feed) => (
                <NavigationLink
                  key={feed.id}
                  to={`/lists/${feed.id}`}
                  icon={RssSimpleIcon}
                >
                  {feed.title}
                </NavigationLink>
              ))}
            </ListSection>

            {followedHashtags.length > 0 && (
              <ListSection
                id='followed-hashtags'
                title={
                  <FormattedMessage
                    id='tabs_bar.followed_hashtags'
                    defaultMessage='Followed Hashtags'
                  />
                }
              >
                {followedHashtags.slice(0, MAX_HASHTAG_COUNT).map((tag) => (
                  <NavigationLink key={tag.name} to={`/tags/${tag.name}`}>
                    #{tag.name}
                  </NavigationLink>
                ))}
                {followedHashtags.length > MAX_HASHTAG_COUNT && (
                  <NavigationLink key='view-all' to='/followed_tags'>
                    <FormattedMessage
                      id='tabs_bar.followed_tags_view_all'
                      defaultMessage='View all'
                    />
                  </NavigationLink>
                )}
              </ListSection>
            )}

            {isManager && (
              <NavigationLink
                withDivider
                as='a'
                href='/admin/reports'
                icon={ShieldStarIcon}
              >
                <FormattedMessage
                  id='navigation_bar.moderation'
                  defaultMessage='Moderation'
                />
              </NavigationLink>
            )}

            {isAdmin && (
              <NavigationLink
                withDivider={!isManager}
                as='a'
                href='/admin/dashboard'
                icon={GavelIcon}
              >
                <FormattedMessage
                  id='navigation_bar.administration'
                  defaultMessage='Administration'
                />
              </NavigationLink>
            )}
          </ul>

          <footer className={classes.footer}>
            <FooterLinks multiColumn={multiColumn} />
          </footer>
        </>
      )}
      {!signedIn && (
        <>
          <ul className={classes.list}>
            <NavigationLink to='/about' icon={InfoIcon}>
              <FormattedMessage
                id='footer.about_this_server'
                defaultMessage='About'
              />
            </NavigationLink>
            {explore ?? (
              <NavigationLink
                to={{
                  pathname: '/search',
                  state: { focusTarget: FOCUS_TARGET.SEARCH },
                }}
                icon={MagnifyingGlassIcon}
                onClick={handleSearchLinkClick}
              >
                <FormattedMessage
                  id='tabs_bar.search'
                  defaultMessage='Search'
                />
              </NavigationLink>
            )}
            {publicFeeds}
          </ul>
          <div className={classes.loggedOutContent}>
            {disabledAccountId ? <DisabledAccountBanner /> : <LoggedOutInfo />}
          </div>
          <footer className={classes.footer}>
            <FooterLinks multiColumn={multiColumn} />
          </footer>
        </>
      )}
      <div
        className={classes.bottomScrollFade}
        data-stuck={!isScrolledToBottom}
      />
      {bottomSensor}
    </nav>
  );
};

const TransientSingleColumnCallout: React.FC = () => (
  <Callout className={classes.callout}>
    <FormattedMessage
      id='navigation_bar.opened_in_single_column_layout'
      defaultMessage='Posts, profiles, and other pages are opened in the single-column layout by default.'
    />
    <br />
    <a href={`/deck${location.pathname}`}>
      <FormattedMessage
        id='navigation_bar.advanced_interface'
        defaultMessage='Open in advanced web interface'
      />
    </a>
  </Callout>
);

export function handleSearchLinkClick() {
  const mainSearchInput = document.querySelector<HTMLInputElement>(
    '[data-column-root] input[data-main-search]',
  );

  // Focus the main search input if we're already on the search page
  if (mainSearchInput) {
    mainSearchInput.focus();
    return;
  }

  // Otherwise, the search element is not on screen yet and
  // the page needs to be rendered first. In this case, we use
  // `invokeVirtualIosKeyboard` to work around an iOS quirk that
  // prevents the virtual keyboard from opening when an element wasn't
  // focused synchronously.
  invokeVirtualIosKeyboard();
}
