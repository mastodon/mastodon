import { useId, useMemo } from 'react';

import classNames from 'classnames';

import type { Merge } from 'type-fest';

import { useToggle } from '@/mastodon/hooks/useToggle';
import { displayMedia, showStatsInFeed } from '@/mastodon/initial_state';
import type { ExpandedStatusShape } from '@/mastodon/models/status';
import { selectMediaFilters } from '@/mastodon/selectors/filters';
import { selectStatusLoadingState } from '@/mastodon/selectors/statuses';
import { createAppSelector, useAppSelector } from '@/mastodon/store';

import { Conceal } from '../conceal';
import { Hotkeys } from '../hotkeys';
import { Poll } from '../poll';

import { StatusActionBar } from './action_bar';
import { StatusAttachments } from './attachments';
import { StatusContent } from './content';
import { StatusHashtagBar } from './hashtag_bar';
import { computeHashtagBarForStatus } from './hashtag_utils';
import { StatusHeader } from './header';
import {
  StatusContext,
  useStatusContext,
  useStatusHandlers,
  useTextForScreenReader,
} from './hooks';
import type { StatusHandlers } from './hooks';
import { StatusMeta } from './meta';
import { StatusPrepend } from './prepend';
import { StatusQuote } from './quote';
import classes from './styles.module.scss';
import { TranslateButton } from './translate';
import type {
  StatusContainerProps,
  StatusContextType,
  StatusVariant,
} from './types';
import { StatusWarning } from './warning';

type StatusProps = Merge<
  Omit<StatusContainerProps, 'account'>,
  {
    accountId?: string;
    contextType?: StatusContextType;
    variant?: StatusVariant;
  }
>;

const selectStatusReblog = createAppSelector(
  [
    (
      state,
      {
        statusId,
        contextType,
      }: { statusId?: string | null; contextType?: StatusContextType },
    ) => selectStatusLoadingState(state, { statusId, contextType }),
  ],
  ({ status, state }) => {
    if (!status) {
      return { state };
    }
    if (!status.reblog) {
      return { status, state };
    }

    const { reblog, ...statusRest } = status;
    return {
      status: reblog,
      parent: statusRest,
      state,
    };
  },
);

export const Status: React.FC<StatusProps> = ({
  id,
  muted,
  skipPrepend,
  unfocusable,
  contextType,
  featured,
  isQuotedPost,
  hidden,
  showActions = true,
  children,
  withCounters = showStatsInFeed ?? true,
  withDismiss,
  onOpen,
  showThread,
  shouldHighlightOnMount,
  variant = contextToVariant(contextType),
  nextId,
}) => {
  // Select data from store
  const { status, parent } = useAppSelector((state) =>
    selectStatusReblog(state, { statusId: id, contextType }),
  );
  const statusId = status?.id;

  // Display
  const screenReaderText = useTextForScreenReader({
    statusId,
    reblogAcct: parent?.account.acct,
    isQuote: isQuotedPost,
  });
  const { statusContent, hashtagsInBar = [] } = useMemo(
    (): Partial<ReturnType<typeof computeHashtagBarForStatus>> =>
      status ? computeHashtagBarForStatus(status) : {},
    [status],
  );
  const contentWrapperId = useId();

  const isNextReplyingToMe = useAppSelector(
    (state) => state.statuses.getIn([nextId, 'in_reply_to_id']) === statusId,
  );

  // Context
  const [filterDisabled, { onToggle: onFilterToggle }] = useToggle();
  const mediaFilters = useAppSelector((state) =>
    selectMediaFilters(state, { statusId, contextType }),
  );
  const [filterMediaDisabled, { onToggle: onFilterMediaToggle }] = useToggle(
    () =>
      mediaFilters.length === 0 &&
      ((displayMedia !== 'hide_all' && !status?.sensitive) ||
        displayMedia === 'show_all'),
  );

  // Handlers
  const handlers = useStatusHandlers({
    status,
    contextType,
    onOpen,
    filterDisabled,
    onFilterToggle,
  });
  const { isFiltered, onTranslate, onOpenCallback, onOpenClick } = handlers;

  if (!status) {
    return null; // loading state
  }

  const hotkeysProps = {
    status,
    onOpen,
    muted,
    unfocusable,
    'data-id': id,
    'data-variant': variant,
    handlers,
  };

  const isHidden =
    (!filterDisabled && isFiltered) || (!!status.spoiler_text && status.hidden);

  if (hidden) {
    return (
      <StatusHotkeys
        {...hotkeysProps}
        className={classNames(!muted && 'focusable')}
      >
        <span>{status.account.display_name || status.account.username}</span>
        {status.spoiler_text && <span>{status.spoiler_text}</span>}
        {!isHidden && <span>{status.content}</span>}
      </StatusHotkeys>
    );
  }

  return (
    <StatusContext.Provider
      value={{
        id,
        contextType,
        variant,
        filterDisabled,
        onFilterToggle,
        filterMediaDisabled,
        onFilterMediaToggle,
      }}
    >
      <StatusHotkeys
        {...hotkeysProps}
        onClick={onOpenClick}
        onAuxClick={onOpenClick}
        className={classNames(
          classes.root,
          variant === 'feed' && classes.variantFeed,
          variant === 'thread' && classes.variantThread,
          variant === 'page' && classes.variantPage,
          isQuotedPost && classes.isQuote,
          shouldHighlightOnMount && classes.isHighlighted,
          status.visibility === 'direct' && classes.isMessage,
          !muted && 'focusable',
        )}
        tabIndex={unfocusable ? undefined : -1}
        data-featured={featured ? 'true' : null}
        aria-label={screenReaderText}
        data-nosnippet={status.account.noindex || undefined}
        data-connect-next={nextId ? isNextReplyingToMe : undefined}
      >
        {!skipPrepend && (
          <StatusPrepend
            status={status}
            reblogId={parent?.id}
            showThread={showThread}
          />
        )}

        <StatusHeader status={status} featured={featured} />

        <div
          className={classNames(
            classes.mainWrapper,
            variant === 'thread' &&
              isNextReplyingToMe &&
              !showThread &&
              classes.connectNextReply,
          )}
        >
          <TranslateButton status={status} onTranslate={onTranslate} />

          <StatusWarning statusId={status.id} wrapperId={contentWrapperId} />

          <Conceal
            active={isHidden}
            className={classNames(
              classes.contentWrapper,
              !filterDisabled && isFiltered && classes.isFiltered,
            )}
            id={contentWrapperId}
          >
            <StatusContent
              status={status}
              statusContent={statusContent}
              onReadMore={onOpenCallback}
              onTranslate={onTranslate}
              collapsible={variant !== 'page'}
            >
              {!!status.poll && (
                <Poll
                  pollId={status.poll}
                  statusUrl={status.uri}
                  accountId={status.account.id}
                  lang={status.translation?.language ?? status.language}
                />
              )}

              <StatusAttachments statusId={status.id} />

              {status.quote && (
                <StatusQuote {...status.quote} parentId={status.id} />
              )}

              {children}
            </StatusContent>

            <StatusHashtagBar
              hashtags={hashtagsInBar}
              accountId={status.account.id}
            />
          </Conceal>

          {(variant === 'page' || (showActions && !isQuotedPost)) && (
            <footer>
              {showActions && !isQuotedPost && (
                <StatusActionBar
                  statusId={status.id}
                  reblogId={parent?.id}
                  withDismiss={withDismiss}
                  withCounters={withCounters}
                  withSecondaryActions={contextType !== 'embed'}
                />
              )}

              {variant === 'page' && <StatusMeta status={status} />}
            </footer>
          )}
        </div>
      </StatusHotkeys>
    </StatusContext.Provider>
  );
};

interface StatusHotkeysProps {
  children: React.ReactNode;
  status: ExpandedStatusShape;
  handlers: Pick<
    StatusHandlers,
    | 'onReply'
    | 'onFavourite'
    | 'onBoost'
    | 'onQuote'
    | 'onMention'
    | 'onOpenCallback'
    | 'onOpenProfile'
    | 'onOpenMedia'
    | 'onToggleHidden'
    | 'onTranslate'
  >;
  onOpen?: () => void;
  muted?: boolean;
  unfocusable?: boolean;
}

const StatusHotkeys = ({
  children,
  status,
  onOpen,
  muted,
  unfocusable,
  handlers,
  ...props
}: StatusHotkeysProps & React.ComponentPropsWithoutRef<'article'>) => {
  const { onFilterMediaToggle } = useStatusContext();

  if (muted) {
    return <article {...props}>{children}</article>;
  }

  return (
    <Hotkeys
      {...props}
      as='article'
      handlers={{
        reply: handlers.onReply,
        favourite: handlers.onFavourite,
        boost: handlers.onBoost,
        quote: handlers.onQuote,
        mention: handlers.onMention,
        open: handlers.onOpenCallback,
        openProfile: handlers.onOpenProfile,
        toggleHidden: handlers.onToggleHidden,
        openMedia: handlers.onOpenMedia,
        onTranslate: handlers.onTranslate,
        toggleSensitive: onFilterMediaToggle,
      }}
      focusable={!unfocusable}
    >
      {children}
    </Hotkeys>
  );
};

function contextToVariant(contextType?: StatusContextType): StatusVariant {
  switch (contextType) {
    case 'composer':
    case 'detailed':
      return 'page';
    case 'thread':
      return 'thread';
    case 'notifications':
    case undefined:
    default:
      return 'feed';
  }
}
