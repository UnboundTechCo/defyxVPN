#pragma once

#include <flutter_linux/flutter_linux.h>

#include <cstdint>
#include <string>

// Reading a method call's arguments and answering it.

// The text map holds for key, or an empty one.
std::string LookupString(FlValue *map, const char *key);

void FinishWithResponse(FlMethodCall *method_call, FlMethodResponse *response);
void FinishWithSuccess(FlMethodCall *method_call, FlValue *result);
void FinishWithBool(FlMethodCall *method_call, bool value);
void FinishWithString(FlMethodCall *method_call, const std::string &value);
void FinishWithInt(FlMethodCall *method_call, int64_t value);
void FinishWithNull(FlMethodCall *method_call);
void FinishWithError(FlMethodCall *method_call, const char *code, const char *message);
void FinishNotImplemented(FlMethodCall *method_call);
