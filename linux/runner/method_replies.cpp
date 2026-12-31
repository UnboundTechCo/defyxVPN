#include "method_replies.h"

std::string LookupString(FlValue *map, const char *key)
{
    if (map == nullptr || fl_value_get_type(map) != FL_VALUE_TYPE_MAP)
    {
        return {};
    }
    FlValue *value = fl_value_lookup_string(map, key);
    if (value != nullptr && fl_value_get_type(value) == FL_VALUE_TYPE_STRING)
    {
        return fl_value_get_string(value);
    }
    return {};
}

void FinishWithResponse(FlMethodCall *method_call, FlMethodResponse *response)
{
    if (method_call == nullptr || response == nullptr)
    {
        g_warning("FinishWithResponse called with null parameters");
        return;
    }

    g_autoptr(GError) error = nullptr;
    if (!fl_method_call_respond(method_call, response, &error))
    {
        g_warning("Failed to send Flutter response: %s", error ? error->message : "unknown error");
    }
}

void FinishWithSuccess(FlMethodCall *method_call, FlValue *result)
{
    g_autoptr(FlMethodResponse) response =
        FL_METHOD_RESPONSE(fl_method_success_response_new(result));
    FinishWithResponse(method_call, response);
}

void FinishWithBool(FlMethodCall *method_call, bool value)
{
    FinishWithSuccess(method_call, fl_value_new_bool(value));
}

void FinishWithString(FlMethodCall *method_call, const std::string &value)
{
    FinishWithSuccess(method_call, fl_value_new_string(value.c_str()));
}

void FinishWithInt(FlMethodCall *method_call, int64_t value)
{
    FinishWithSuccess(method_call, fl_value_new_int(value));
}

void FinishWithNull(FlMethodCall *method_call)
{
    FinishWithSuccess(method_call, fl_value_new_null());
}

void FinishWithError(FlMethodCall *method_call,
                     const char *code,
                     const char *message)
{
    g_autoptr(FlMethodResponse) response = FL_METHOD_RESPONSE(
        fl_method_error_response_new(code, message, nullptr));
    FinishWithResponse(method_call, response);
}

void FinishNotImplemented(FlMethodCall *method_call)
{
    g_autoptr(FlMethodResponse) response =
        FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
    FinishWithResponse(method_call, response);
}
