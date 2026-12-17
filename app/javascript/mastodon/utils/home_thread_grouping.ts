/**
 * [답글 이어 보기] 홈 타임라인에서 글과 답글을 트위터처럼 세로선으로 잇는다.
 *
 * 하는 일:
 *   타임라인에 "원글"과 그 "답글"이 함께 있으면 한 덩어리로 모은다.
 *   (작성자가 같든 다르든 상관없음 → 답글 관계를 보여 주는 것이 목적)
 *
 *   - 원글은 맨 위, 답글은 최신 답글이 위로 오게(최신 순서) 보여 준다.
 *   - 덩어리가 3개 이하 → 전부 보여 준다.
 *   - 4개 이상          → 원글 1개 + "더 많은 답글 보기" + 최신 답글 2개
 *   - 바로 위 글이 부모가 아닌 답글은 선 대신 "OO님에게 답장" 이 표시된다.
 *
 * 이 파일은 화면을 그리지 않는다. 글 ID 목록만 다시 짜서 돌려준다.
 * (화면 그리기는 components/status_list.jsx 가 담당)
 */
import type { List as ImmutableList, Map as ImmutableMap } from 'immutable';

import { isNonStatusId } from '@/mastodon/actions/timelines_typed';
import { compareId } from '@/mastodon/compare_id';

/** 한 덩어리에서 보여 줄 최대 글 수 (원글 1 + 최신 답글 2) */
export const MAX_VISIBLE = 3;

/**
 * 글이 아닌 "가짜 줄"을 나타내는 ID 앞부분.
 * 실제 글 ID(숫자)와 겹치지 않도록 문자로 시작한다.
 *   - thread-gap:<원글ID>:<숨긴 수>  → 중간에 끼는 "더 많은 답글 보기" 링크
 *   - thread-end:<원글ID>            → 덩어리 끝 구분선 (글자 없음)
 */
export const THREAD_GAP_PREFIX = 'thread-gap:';
export const THREAD_END_PREFIX = 'thread-end:';

export const isThreadGapId = (id: unknown): id is string =>
  typeof id === 'string' && id.startsWith(THREAD_GAP_PREFIX);

export const isThreadEndId = (id: unknown): id is string =>
  typeof id === 'string' && id.startsWith(THREAD_END_PREFIX);

export const parseThreadGapId = (id: string) => {
  const [, rootId, hidden] = id.split(':');
  return { rootId: rootId ?? '', hiddenCount: Number(hidden ?? 0) };
};

/**
 * 각 글이 앞/뒤 누구와 선으로 이어지는지에 대한 정보.
 * status.jsx 가 원래 상세 페이지에서 쓰던 previousId / nextId / rootId 를
 * 그대로 재사용해서, 이미 있는 세로선(status__line) 그리기를 활용한다.
 *   - previousId: 이 글의 부모와 같으면 → 위쪽으로 선
 *   - nextId:     그 글의 부모가 이 글이면 → 아래쪽으로 선
 */
export interface ThreadLink {
  previousId?: string;
  nextId?: string;
  /**
   * 값이 있으면 status.jsx 가 'status--in-thread' 클래스를 붙여
   * 본문을 아바타 오른쪽으로 들여쓰고, 글 사이 구분선을 없앤다.
   * 진짜 글 ID를 넣으면 상세 페이지용 테두리 규칙이 잘못 걸리므로
   * 어떤 글 ID와도 겹치지 않는 문자열을 넣는다.
   */
  rootId: string;
}

export interface GroupedTimeline {
  ids: ImmutableList<string>;
  links: Record<string, ThreadLink>;
}

type StatusMap = ImmutableMap<string, ImmutableMap<string, unknown>>;

/**
 * @param ids      화면에 보여 줄 글 ID 목록 (최신 글이 앞쪽)
 * @param statuses 스토어에 있는 전체 글 데이터
 */
export function groupReplyThreads(
  ids: ImmutableList<string>,
  statuses: StatusMap,
): GroupedTimeline {
  const inTimeline = new Set(ids.filter((id) => !isNonStatusId(id)));

  // 1) 각 글의 "원글(root)" 찾기
  //    부모 글이 지금 타임라인에 있으면 계속 위로 따라 올라간다.
  const rootOf = new Map<string, string>();

  const findRoot = (id: string): string => {
    const cached = rootOf.get(id);
    if (cached) return cached;

    let current = id;
    const visited = new Set<string>(); // 혹시 모를 무한 루프 방지

    for (;;) {
      visited.add(current);
      const status = statuses.get(current);
      if (!status || status.get('reblog')) break; // 부스트는 묶지 않음

      const parentId = status.get('in_reply_to_id') as string | null;
      if (!parentId || !inTimeline.has(parentId) || visited.has(parentId)) {
        break;
      }

      current = parentId;
    }

    rootOf.set(id, current);
    return current;
  };

  // 2) 원글별로 글 모으기
  const members = new Map<string, string[]>();
  inTimeline.forEach((id) => {
    const root = findRoot(id);
    const list = members.get(root) ?? [];
    list.push(id);
    members.set(root, list);
  });

  // 3) 새 ID 목록 만들기
  //    - 혼자인 글은 그대로
  //    - 덩어리는 "가장 최신 글"이 원래 있던 자리에 한 번만 넣는다
  const result: string[] = [];
  const links: Record<string, ThreadLink> = {};
  const placed = new Set<string>();

  ids.forEach((id) => {
    if (isNonStatusId(id)) {
      result.push(id);
      return;
    }

    const root = findRoot(id);
    const group = members.get(root) ?? [id];

    if (group.length < 2) {
      result.push(id); // 묶을 게 없으면 원래대로
      return;
    }

    if (placed.has(root)) return; // 이미 넣은 덩어리
    placed.add(root);

    // 원글은 맨 위, 답글은 "최신 답글이 위로" (최신 순서)
    const sorted = [...group].sort(compareId); // 오래된 → 최신
    const first = sorted[0] as string;
    const repliesNewestFirst = sorted.slice(1).reverse();
    const rootId = `home-thread:${root}`;

    // 답글이 많으면 최신 2개만 보여 주고 나머지는 "더 많은 답글 보기"로 접는다
    const shownReplies = repliesNewestFirst.slice(0, MAX_VISIBLE - 1);
    const hiddenCount = repliesNewestFirst.length - shownReplies.length;
    const hasGap = hiddenCount > 0;

    // 화면에 실제로 나올 글 순서
    const visible = [first, ...shownReplies];

    const parentOf = (statusId?: string) =>
      statusId
        ? (statuses.getIn([statusId, 'in_reply_to_id']) as string | null)
        : null;

    visible.forEach((memberId, i) => {
      const above = i === 1 && hasGap ? undefined : visible[i - 1]; // 접힌 자리 바로 아래면 "위 글 없음"
      const below = visible[i + 1];

      links[memberId] = {
        // 바로 위 글이 진짜 부모일 때만 넘긴다
        //  → 위로 선이 이어지고, "OO님에게 답장" 표시는 생략된다.
        //  → 부모가 아니면 넘기지 않으므로 선 없이 "OO님에게 답장" 이 표시된다.
        previousId: above && parentOf(memberId) === above ? above : undefined,

        // 아래로 선을 그을지:
        //  - 원글 아래가 접힌 자리면 → 원글의 답글 아무거나 넘겨서 선을 이어 줌
        //  - 그 외에는 바로 아래 글이 이 글의 답글일 때만 이어짐(status.jsx 가 판단)
        nextId:
          i === 0 && hasGap
            ? sorted.find((id) => parentOf(id) === memberId)
            : below,
        rootId,
      };
    });

    // 목록에 넣기: 원글 → (접힌 자리) → 최신 답글들
    result.push(first);
    if (hasGap) {
      result.push(`${THREAD_GAP_PREFIX}${first}:${hiddenCount}`);
    }
    result.push(...shownReplies);

    // 덩어리 끝 구분선 (글자 없이 선만)
    result.push(`${THREAD_END_PREFIX}${root}`);
  });

  return { ids: ids.clear().push(...result), links };
}
