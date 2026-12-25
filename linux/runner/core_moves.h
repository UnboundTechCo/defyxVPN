#pragma once

namespace defyx_core {
// Finds the moves' exports in the core library, or forgets them for
// nullptr. None is required: a library too old for a move can't start it.
void LoadMoves(void* library);
} // namespace defyx_core
