#ifndef RUNNER_CORE_DATA_DIR_H_
#define RUNNER_CORE_DATA_DIR_H_

#include <string>

// The folder the core keeps its files in (the Warp identity, what it
// learned per network, the configs it remembers, the saved flowline):
// $XDG_DATA_HOME/defyx, usually ~/.local/share/defyx. It used to be
// /tmp/defyx, which is emptied at every reboot; files found there are
// copied over once. The folder is created if needed.
std::string CoreDataDir();

#endif  // RUNNER_CORE_DATA_DIR_H_
