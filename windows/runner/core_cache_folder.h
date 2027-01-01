#pragma once

#include <filesystem>

// Empties the core's folder, which after an update can hold data the new
// version can't parse, and makes it when it's missing. The last flowline the
// device downloaded stays: the core checks it before it uses it, and without
// it the app would go back to the one from its build until the next download.
void ClearCoreCacheFolder(const std::filesystem::path& folder);
