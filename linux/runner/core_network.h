#pragma once

namespace defyx_core {
// Finds the core library's export for a network change, or forgets it for
// nullptr. It isn't required: a library without it learns of a change at the
// next connect.
void LoadNetwork(void* library);
} // namespace defyx_core
