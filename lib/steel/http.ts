/**
 * fetch with small retry/backoff for flaky upstreams (egress proxies, GDELT's
 * 1-req/5s rate limit). Returns null instead of throwing so callers can
 * degrade gracefully.
 */
export async function fetchWithRetry(
  url: string,
  init: RequestInit & { next?: { revalidate: number } },
  attempts = 3,
  backoffMs = 3000
): Promise<Response | null> {
  for (let i = 0; i < attempts; i++) {
    try {
      const res = await fetch(url, init);
      if (res.ok) return res;
      // 429: respect the rate limit with a longer pause before retrying
      if (res.status === 429 && i < attempts - 1) {
        await sleep(6000);
        continue;
      }
    } catch {
      // network error — fall through to backoff
    }
    if (i < attempts - 1) await sleep(backoffMs * (i + 1));
  }
  return null;
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}
