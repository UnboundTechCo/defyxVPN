// The GitHub release's "What's Changed" section, which people who download the
// Linux and Windows files read. github-release.yml starts it from
// .github/release_message.md with a placeholder; promoting fills in the notes.

const HEADING = "### What's Changed:"
/** The heading, what follows it, and the rule that ends the section. */
const SECTION = /(### What's Changed:[^\S\n]*\n)[\s\S]*?(\n<hr \/>)/

const listOf = (lines) => lines.map((line) => `- ${line}`).join('\n')

/** The English changes, then the Persian ones, right to left. */
export const changesSection = (notes) =>
  [listOf(notes.en), ...(notes.fa ? [`<div dir="rtl">\n\n${listOf(notes.fa)}\n\n</div>`] : [])].join('\n\n')

/** The body with its section holding the notes; a body without one gets it at the end. */
export const withChanges = (body, notes) => {
  const section = changesSection(notes)
  const text = body ?? ''
  if (SECTION.test(text)) return text.replace(SECTION, (_, head, end) => `${head}\n${section}\n${end}`)
  return `${text.trimEnd()}\n\n${HEADING}\n\n${section}\n`.trimStart()
}
