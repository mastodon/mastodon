import { fromJS } from 'immutable';

import type { RootState } from '@/mastodon/store';

import { selectStatusFilters } from './filters';

const makeState = ({
  authorId = '2',
  boosterId,
}: {
  authorId?: string;
  boosterId?: string;
} = {}) => {
  const statuses: Record<string, unknown> = {
    '10': {
      id: '10',
      account: authorId,
      reblog: null,
      filtered: [{ filter: '1' }],
    },
  };

  if (boosterId) {
    statuses['11'] = {
      id: '11',
      account: boosterId,
      reblog: '10',
      filtered: [{ filter: '1' }],
    };
  }

  return {
    statuses: fromJS(statuses),
    accounts: fromJS({
      '1': { id: '1', acct: 'me' },
      '2': { id: '2', acct: 'other' },
    }),
    filters: fromJS({
      '1': {
        id: '1',
        title: 'keyword',
        context: ['account'],
        expires_at: null,
        filter_action: 'warn',
      },
    }),
    meta: fromJS({ me: '1' }),
  } as unknown as RootState;
};

describe('selectStatusFilters', () => {
  it("does not apply filters to the signed-in user's own post", () => {
    const result = selectStatusFilters(makeState({ authorId: '1' }), {
      statusId: '10',
      contextType: 'account',
    });

    expect(result.filters).toEqual([]);
    expect(result.filterAction).toBeNull();
  });

  it("applies filters to another user's post", () => {
    const result = selectStatusFilters(makeState({ authorId: '2' }), {
      statusId: '10',
      contextType: 'account',
    });

    expect(result.filters).toHaveLength(1);
    expect(result.filterAction).toBe('warn');
  });

  it("does not apply filters to the signed-in user's post boosted by someone else", () => {
    const result = selectStatusFilters(
      makeState({ authorId: '1', boosterId: '2' }),
      {
        statusId: '11',
        contextType: 'account',
      },
    );

    expect(result.filters).toEqual([]);
    expect(result.filterAction).toBeNull();
  });

  it("applies filters to another user's post boosted by the signed-in user", () => {
    const result = selectStatusFilters(
      makeState({ authorId: '2', boosterId: '1' }),
      {
        statusId: '11',
        contextType: 'account',
      },
    );

    expect(result.filters).toHaveLength(1);
    expect(result.filterAction).toBe('warn');
  });
});
