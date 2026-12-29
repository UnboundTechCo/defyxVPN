#include "app/prompt.h"

#include <termios.h>
#include <unistd.h>

#include <iostream>

namespace defyx_cli {

std::string Ask(const std::string& question) {
  std::cerr << question << std::flush;
  return ReadStdinLine();
}

std::string AskSecret(const std::string& question) {
  std::cerr << question << std::flush;
  termios saved{};
  const bool terminal = tcgetattr(STDIN_FILENO, &saved) == 0;
  if (terminal) {
    termios hidden = saved;
    hidden.c_lflag &= static_cast<tcflag_t>(~ECHO);
    tcsetattr(STDIN_FILENO, TCSAFLUSH, &hidden);
  }
  const std::string secret = ReadStdinLine();
  if (terminal) {
    tcsetattr(STDIN_FILENO, TCSAFLUSH, &saved);
    std::cerr << std::endl;
  }
  return secret;
}

std::string ReadStdinLine() {
  std::string line;
  std::getline(std::cin, line);
  if (!line.empty() && line.back() == '\r') line.pop_back();
  return line;
}

}  // namespace defyx_cli
