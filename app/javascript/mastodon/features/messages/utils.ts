/**
 * [채팅] 화면 표시용 도우미 함수.
 */

/**
 * 게시물 HTML → 채팅에 보여 줄 "순수 글자".
 *
 * DM 은 참가자 @멘션이 본문 앞에 붙어 있으므로, 멘션 링크를 지우고
 * 문단/줄바꿈만 살려서 글자로 바꾼다.
 * (HTML 을 그대로 화면에 넣지 않고 글자만 쓰기 때문에 안전하다)
 */
export const toChatText = (html: string | undefined) => {
  if (!html) return '';

  const doc = new DOMParser().parseFromString(html, 'text/html');

  // 멘션(@아이디) 링크 제거
  doc.querySelectorAll('.h-card, a.mention:not(.hashtag)').forEach((el) => {
    el.remove();
  });

  // <br> → 줄바꿈, 문단 사이 → 빈 줄
  doc.querySelectorAll('br').forEach((br) => {
    br.replaceWith('\n');
  });
  const paragraphs = Array.from(doc.querySelectorAll('p')).map(
    (p) => p.textContent,
  );

  const text =
    paragraphs.length > 0 ? paragraphs.join('\n\n') : doc.body.textContent;

  return text.trim();
};

/** 목록에 보여 줄 짧은 시간 (오늘이면 시:분, 아니면 월/일) */
export const formatShortTime = (iso: string, locale: string) => {
  const date = new Date(iso);
  const now = new Date();
  const sameDay = date.toDateString() === now.toDateString();

  return sameDay
    ? date.toLocaleTimeString(locale, { hour: 'numeric', minute: '2-digit' })
    : date.toLocaleDateString(locale, { month: 'short', day: 'numeric' });
};

/**
 * [채팅] 지금 로그인한 사람이 관리자인지.
 * 마스토돈 역할 권한 중 "관리자(administrator)" 비트(1)를 확인한다.
 * (화면에서 버튼을 보여 줄지만 정하고, 실제 허용 여부는 서버가 판단한다)
 */
export const isAdministrator = (permissions: number) => (permissions & 1) === 1;

/** [채팅] 방 제목: 이름이 있으면 이름, 없으면 참가자 이름들 */
export const conversationTitle = (
  name: string | null | undefined,
  accounts: { display_name: string; username: string }[],
) => {
  // 공백뿐인 이름은 이름이 없는 것으로 본다
  const trimmed = name?.trim();
  if (trimmed) return trimmed;

  const names = accounts.map((a) => a.display_name || a.username).join(', ');
  return names.length > 0 ? names : '…';
};
