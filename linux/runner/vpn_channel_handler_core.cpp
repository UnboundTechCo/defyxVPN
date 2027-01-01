// What the app tells the core beside its commands: that the device moved to
// another network, and the user's Like or Dislike of the connection in use.
// And what it asks at any time: how much data went through.
#include "vpn_channel_handler.h"

#include <cstring>

#include "defyx_core.h"
#include "method_replies.h"

bool VPNChannelHandler::TellCore(FlMethodCall *method_call)
{
    const gchar *method = fl_method_call_get_name(method_call);
    FlValue *args = fl_method_call_get_args(method_call);
    if (strcmp(method, "networkChanged") == 0)
    {
        defyx_core::NetworkChanged(LookupString(args, "link"));
        FinishWithBool(method_call, true);
        return true;
    }
    if (strcmp(method, "rateConnection") == 0)
    {
        const bool good = LookupString(args, "good") == "true";
        FinishWithBool(method_call, defyx_core::RateConnection(good));
        return true;
    }
    if (strcmp(method, "getDataUse") == 0 || strcmp(method, "getLiveDataUse") == 0)
    {
        FinishWithString(method_call, defyx_core::GetDataUse());
        return true;
    }
    return false;
}
