#include "app/printer.h"

#include <ctime>
#include <iomanip>

namespace defyx_cli {
namespace {

void Row(std::ostream& out, const std::string& name, const std::string& text,
         int width = 10) {
  out << std::left << std::setw(width) << (name + ":") << text << "\n";
}

void PrintAccountLine(const Json& account, std::ostream& out) {
  if (!account.value("signed_in", false)) {
    return Row(out, "Premium", "not signed in");
  }
  const std::string email = TextOf(account, "email");
  Row(out, "Premium",
      "signed in" + (email.empty() ? std::string(" with a code")
                                   : " as " + email));
}

void PrintStatus(const Json& reply, std::ostream& out) {
  const Json status = reply.value("status", Json::object());
  const std::string state = TextOf(status, "state");
  Row(out, "State", state);
  const std::string mode = TextOf(status, "mode");
  if (!mode.empty()) {
    Row(out, "Mode", mode == "tun" ? "tun (all traffic)"
                                   : "proxy, " + TextOf(status, "proxy"));
  }
  if (!TextOf(status, "method").empty()) {
    const long long step = NumberOf(status, "step");
    const long long steps = NumberOf(status, "steps");
    Row(out, "Method", TextOf(status, "method") +
                           (steps > 0 ? " (" + std::to_string(step) + " of " +
                                            std::to_string(steps) + ")"
                                      : ""));
  }
  if (NumberOf(status, "since") > 0) {
    Row(out, "Up for", Ago(std::time(nullptr) - NumberOf(status, "since")));
  }
  if (!TextOf(status, "country").empty() || NumberOf(status, "ping") > 0) {
    Row(out, "Exit", TextOf(status, "country") + "  ping " +
                         std::to_string(NumberOf(status, "ping")) + " ms");
  }
  if (reply.contains("account")) PrintAccountLine(reply["account"], out);
  if (!TextOf(status, "error").empty()) Row(out, "Note", TextOf(status, "error"));
}

void PrintMethods(const Json& methods, std::ostream& out) {
  if (!methods.is_array() || methods.empty()) {
    out << "No methods yet: the FlowLine has not been fetched "
           "(defyx methods refresh).\n";
    return;
  }
  int number = 0;
  for (const Json& method : methods) {
    out << std::right << std::setw(3) << ++number << "  "
        << (method.value("enabled", false) ? "[on] " : "[off]") << " "
        << TextOf(method, "label");
    const std::string section = TextOf(method, "section");
    if (section != "builtin") out << "  (" << section;
    if (!TextOf(method, "plan").empty()) out << ", " << TextOf(method, "plan");
    if (!TextOf(method, "expires").empty()) {
      out << ", until " << TextOf(method, "expires");
    }
    if (section != "builtin") out << ")";
    out << "\n";
  }
}

void PrintAccount(const Json& account, std::ostream& out) {
  PrintAccountLine(account, out);
  if (NumberOf(account, "expires") > 0) {
    const std::time_t expires = NumberOf(account, "expires");
    char date[32];
    std::strftime(date, sizeof(date), "%Y-%m-%d", std::gmtime(&expires));
    Row(out, "Sign-in", std::string("valid until ") + date);
  }
  const Json methods = account.value("methods", Json::array());
  if (!methods.empty()) {
    out << "Methods of the account:\n";
    PrintMethods(methods, out);
  }
}

void PrintSettings(const Json& reply, std::ostream& out) {
  const Json settings = reply.value("settings", Json::object());
  const auto on = [](bool value) { return value ? "on" : "off"; };
  Row(out, "mode", TextOf(settings, "mode"), 14);
  Row(out, "deep-scan", on(settings.value("deep_scan", false)), 14);
  Row(out, "reports", on(settings.value("reports", false)), 14);
  Row(out, "auto-connect", on(settings.value("auto_connect", false)), 14);
  if (!TextOf(reply, "note").empty()) out << "Note: " << TextOf(reply, "note") << "\n";
}

}  // namespace

std::string Ago(long long seconds) {
  if (seconds < 60) return std::to_string(seconds < 0 ? 0 : seconds) + "s";
  const long long minutes = seconds / 60;
  if (minutes < 60) return std::to_string(minutes) + "m";
  const long long hours = minutes / 60;
  if (hours < 24) {
    return std::to_string(hours) + "h " + std::to_string(minutes % 60) + "m";
  }
  return std::to_string(hours / 24) + "d " + std::to_string(hours % 24) + "h";
}

void PrintReply(const std::string& command, const Json& reply,
                std::ostream& out, std::ostream& err) {
  if (!reply.value("ok", false)) {
    err << "defyx: " << TextOf(reply, "error") << "\n";
  } else if (command.rfind("methods", 0) == 0) {
    PrintMethods(reply.value("methods", Json::array()), out);
  } else if (command.rfind("settings", 0) == 0) {
    PrintSettings(reply, out);
  } else if (command.rfind("login", 0) == 0 || command == "logout" ||
             command == "account") {
    PrintAccount(reply.value("account", Json::object()), out);
  } else {
    PrintStatus(reply, out);
  }
}

}  // namespace defyx_cli
