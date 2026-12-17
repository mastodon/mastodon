/**
 * [채팅] 새 메시지 감시기 (앱 전체에서 하나만 돈다)
 *
 * DM 은 알림창에 알림을 만들지 않기 때문에(서버에서 막음),
 * 이 감시기가 방 목록을 주기적으로 받아서
 *   1) 안 읽은 방 개수   → 왼쪽 메뉴 "채팅" 숫자 배지
 *   2) 새로 도착한 메시지 → 화면 위쪽 채팅 알림 팝업
 * 두 곳에 알려 준다. (요청은 한 번만 보내고 결과를 나눠 씀)
 */
import { useEffect, useState } from 'react';

import { me } from 'mastodon/initial_state';

import type { ApiConversationJSON } from './api';
import { fetchConversations } from './api';

/** 새 메시지 확인 주기 (15초) */
const POLL_INTERVAL = 15000;

type Listener = () => void;
type NewMessageListener = (conversation: ApiConversationJSON) => void;

let conversations: ApiConversationJSON[] = [];
let loadedOnce = false;
let users = 0; // 감시기를 쓰는 화면 수 (0 이 되면 멈춤)
let timer: ReturnType<typeof setInterval> | undefined;

const listeners = new Set<Listener>();
const newMessageListeners = new Set<NewMessageListener>();

/** 방별로 마지막으로 본 메시지 ID (새 메시지 판단용) */
const lastSeenStatusId = new Map<string, string>();

const load = () => {
  if (document.visibilityState === 'hidden') return;

  fetchConversations()
    .then((list) => {
      list.forEach((c) => {
        const statusId = c.last_status?.id;
        if (!statusId) return;

        const prev = lastSeenStatusId.get(c.id);
        lastSeenStatusId.set(c.id, statusId);

        // 처음 불러올 때는 "새 메시지"로 치지 않는다 (예전 메시지 알림 폭탄 방지)
        // 이후에 마지막 메시지가 바뀌었고, 안 읽음이고, 내가 보낸 게 아니면 → 새 메시지
        const isNew =
          loadedOnce &&
          prev !== statusId &&
          c.unread &&
          c.last_status?.account.id !== me;

        if (isNew) {
          newMessageListeners.forEach((fn) => {
            fn(c);
          });
        }
      });

      conversations = list;
      loadedOnce = true;
      listeners.forEach((fn) => {
        fn();
      });

      return list;
    })
    .catch(() => undefined);
};

const start = () => {
  users += 1;
  if (users === 1) {
    load();
    timer = setInterval(load, POLL_INTERVAL);
  }
};

const stop = () => {
  users -= 1;
  if (users === 0 && timer) {
    clearInterval(timer);
    timer = undefined;
  }
};

/** 채팅 페이지에서 읽음/보내기 등을 했을 때 바로 다시 확인하라고 알림 */
export const notifyChatChanged = () => {
  load();
};

/** 안 읽은 채팅방 수 */
export const useUnreadChatCount = (enabled: boolean) => {
  const [count, setCount] = useState(0);

  useEffect(() => {
    if (!enabled) return; // 로그인 안 했으면 감시하지 않음

    const update = () => {
      setCount(conversations.filter((c) => c.unread).length);
    };

    listeners.add(update);
    start();

    return () => {
      listeners.delete(update);
      stop();
    };
  }, [enabled]);

  return count;
};

/** 새 메시지가 도착할 때마다 callback 을 부른다 */
export const useNewChatMessage = (
  enabled: boolean,
  callback: NewMessageListener,
) => {
  useEffect(() => {
    if (!enabled) return;

    newMessageListeners.add(callback);
    start();

    return () => {
      newMessageListeners.delete(callback);
      stop();
    };
  }, [enabled, callback]);
};
