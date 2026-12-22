// Release notes come as { en: ["…"], fa: […], ru: […], zh: […] }, one string per change.

/** The notes for a store's language ("ru-RU", "zh-Hans"), or the English ones. */
export const notesFor = (notes, locale) => {
  const lines = notes[locale.toLowerCase().split(/[-_]/)[0]] ?? notes.en
  return lines.map((line) => `• ${line}`).join('\n')
}

export const parseNotes = (json) => {
  const notes = JSON.parse(json || '{}')
  const valid = (lines) =>
    Array.isArray(lines) && lines.length > 0 && lines.every((line) => typeof line === 'string' && line.trim())
  if (!valid(notes.en)) throw new Error('Notes need at least one English line')
  for (const [language, lines] of Object.entries(notes)) {
    if (!valid(lines)) throw new Error(`The ${language} notes are not a list of lines`)
  }
  return notes
}
