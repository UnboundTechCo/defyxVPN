#pragma once

#include <windows.h>

// The window's place, size and state, kept between runs under
// HKEY_CURRENT_USER\Software\DefyxVPN. Values are signed, stored as DWORDs.
bool ReadWindowValue(const wchar_t* name, LONG* value);
void WriteWindowValue(const wchar_t* name, LONG value);
