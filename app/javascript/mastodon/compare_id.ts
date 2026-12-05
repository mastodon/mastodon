export function compareId(id1: string | null, id2: string | null) {
  if (id1 === id2) {
    return 0;
  }

  if (id1 === null) {
    return 1;
  } else if (id2 === null) {
    return -1;
  }

  if (id1.length === id2.length) {
    return id1 > id2 ? 1 : -1;
  } else {
    return id1.length > id2.length ? 1 : -1;
  }
}
