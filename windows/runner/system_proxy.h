#pragma once

// Turns the Windows proxy off if it still points at the core.
//
// In "System Proxy" mode the core sets the proxy when it connects and clears it
// when it disconnects. If the app ends in between, nothing answers there any
// more and browsers have no internet. So the app calls this on its way out, and
// when it starts, in case the last run was killed.
void ClearCoreProxy();
