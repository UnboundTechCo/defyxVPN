/** A stand-in store client: answers from `routes` ("GET /path" → body) and records calls. */
export const fakeStore = (routes) => {
  const calls = []
  const client = async (method, path, body) => {
    calls.push({ method, path, body })
    const key = Object.keys(routes).find((route) => {
      const [m, p] = route.split(' ')
      return m === method && (path === p || path.startsWith(`${p}?`))
    })
    if (!key) {
      if (method !== 'GET') return {}
      throw Object.assign(new Error(`No route for ${method} ${path}`), { status: 404 })
    }
    const answer = routes[key]
    if (answer instanceof Error) throw answer
    return answer
  }
  const sent = (method, start) => calls.filter((c) => c.method === method && c.path.startsWith(start))
  return { client, calls, sent }
}
