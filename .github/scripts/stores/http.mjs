// A JSON client for the store APIs. This repository is public, and so are its
// logs: errors carry the status and the store's error code, never its message,
// which can name accounts.

export class StoreError extends Error {}

const errorCode = (body) =>
  body?.errors?.[0]?.code ??
  body?.error?.status ??
  body?.code ??
  (typeof body?.error === 'string' ? body.error : undefined)

/** `send(method, path, body)` for one store; answers the parsed body or null. */
export const jsonClient = (store, base, headers, fetcher = fetch) => {
  return async (method, path, body) => {
    const response = await fetcher(base + path, {
      method,
      headers: { ...headers, ...(body && { 'Content-Type': 'application/json' }) },
      ...(body && { body: JSON.stringify(body) }),
      signal: AbortSignal.timeout(60_000)
    })
    const text = await response.text()
    let data = null
    try {
      data = text ? JSON.parse(text) : null
    } catch {
      // Not JSON: only the status says something.
    }
    if (response.ok) return data
    const code = errorCode(data)
    const error = new StoreError(`${store} ${response.status}${code ? ` ${code}` : ''} (${method})`)
    error.status = response.status
    throw error
  }
}

/** An access token from an OAuth token endpoint. */
export const accessToken = async (store, url, form, fetcher = fetch) => {
  const response = await fetcher(url, {
    method: 'POST',
    body: new URLSearchParams(form),
    signal: AbortSignal.timeout(30_000)
  })
  if (!response.ok) throw new StoreError(`${store} refused the sign-in (${response.status})`)
  return (await response.json()).access_token
}
