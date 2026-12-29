#include "app/usage.h"

namespace defyx_cli {

void PrintUsage(std::ostream& out) {
  out << R"(Defyx VPN for the command line.

The daemon holds the connection; every other command talks to it.

  defyx daemon [--core PATH] [--connect] [--group NAME] [--verbose]
                                 run the daemon (as root for tun mode);
                                 --verbose also logs what the core prints,
                                 hosts it connects to included

Connection
  defyx status                   where the connection is
  defyx connect [--wait] [--timeout SECONDS]
                                 connect; --wait returns once connected (0)
                                 or failed (1)
  defyx disconnect
  defyx next [config|method]     try the next config of this method, or the
  defyx previous [config|method] next method; previous goes back
  defyx ping                     measure the ping and the exit country again

Methods
  defyx methods                  the methods, in the order they are tried
  defyx methods enable NAME...   NAME is a label or a number from the list
  defyx methods disable NAME...
  defyx methods move NAME PLACE  try NAME at PLACE (1 is first)
  defyx methods reset            the FlowLine's own order and choice
  defyx methods refresh          fetch the FlowLine again

Settings
  defyx settings                 the settings
  defyx settings set mode proxy|tun
                                 proxy: apps use SOCKS5 at 127.0.0.1:5000
                                 tun: all traffic (needs a root daemon)
  defyx settings set deep-scan on|off
  defyx settings set reports on|off
                                 share what the core finds of each server
  defyx settings set auto-connect on|off
                                 connect whenever the daemon starts

Defyx Premium
  defyx login [EMAIL] [--stdin]  sign in; the password is asked for, or read
                                 from standard input with --stdin
  defyx login --code [--stdin]   sign in with an access code
  defyx account                  the sign-in and the account's methods
  defyx logout

Options for every command
  --json                         print the daemon's reply as JSON
  --socket PATH                  the daemon's socket (also $DEFYX_SOCKET)

Exit codes: 0 done, 1 refused or failed, 2 wrong usage, 3 no daemon.
)";
}

}  // namespace defyx_cli
