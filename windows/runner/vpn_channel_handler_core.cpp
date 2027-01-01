// What the app tells the core beside its commands: that the device moved to
// another network, and the user's Like or Dislike of the connection in use.
// And what it asks at any time: how much data went through.
#include "vpn_channel_handler.h"

#include <string>
#include <variant>

#include "dxcore_bridge.h"

namespace {
// The text the app passed as key, or an empty one.
std::string Argument(const flutter::MethodCall<flutter::EncodableValue>& call,
                     const char* key) {
  const auto* arguments = std::get_if<flutter::EncodableMap>(call.arguments());
  if (!arguments) return {};
  const auto found = arguments->find(flutter::EncodableValue(key));
  if (found == arguments->end()) return {};
  const auto* text = std::get_if<std::string>(&found->second);
  return text ? *text : std::string();
}
}  // namespace

bool VPNChannelHandler::TellCore(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    flutter::MethodResult<flutter::EncodableValue>& result) {
  if (call.method_name() == "networkChanged") {
    dxcore_->NetworkChanged(Argument(call, "link"));
    result.Success(flutter::EncodableValue(true));
    return true;
  }
  if (call.method_name() == "rateConnection") {
    const bool good = Argument(call, "good") == "true";
    result.Success(flutter::EncodableValue(dxcore_->RateConnection(good)));
    return true;
  }
  if (call.method_name() == "getDataUse" ||
      call.method_name() == "getLiveDataUse") {
    result.Success(flutter::EncodableValue(dxcore_->GetDataUse()));
    return true;
  }
  return false;
}
