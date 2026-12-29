#pragma once

namespace defyx_core {
// Finds the core library's exports for a network change and a rating, or
// forgets them for nullptr. Neither is required: a library without the first
// learns of a change at the next connect, one without the second takes no
// ratings.
void LoadNotes(void* library);
} // namespace defyx_core
