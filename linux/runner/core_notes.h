#pragma once

namespace defyx_core {
// Finds the core library's exports for a network change, a rating and the
// data that went through, or forgets them for nullptr. None is required: a
// library without the first learns of a change at the next connect, one
// without the others takes no ratings and counts nothing.
void LoadNotes(void* library);
} // namespace defyx_core
