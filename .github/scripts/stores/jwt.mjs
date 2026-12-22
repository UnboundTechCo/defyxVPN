import { sign } from 'node:crypto'

const encode = (value) => Buffer.from(JSON.stringify(value)).toString('base64url')

/** A signed JWT: ES256 for App Store Connect, RS256 for Google. */
export const signJwt = (alg, header, claims, privateKey) => {
  const content = `${encode({ alg, typ: 'JWT', ...header })}.${encode(claims)}`
  const key = alg === 'ES256' ? { key: privateKey, dsaEncoding: 'ieee-p1363' } : privateKey
  return `${content}.${sign('sha256', Buffer.from(content), key).toString('base64url')}`
}
