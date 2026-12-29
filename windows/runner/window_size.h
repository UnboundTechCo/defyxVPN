#pragma once

#include <windows.h>

// The window's size when it first opens, and the least it can be made, in
// logical pixels. Larger, the app scales its layout up evenly.
constexpr int kWindowWidth = 400;
constexpr int kWindowHeight = 700;

// Keeps |window| from being made smaller than its default size.
void LimitWindowSize(HWND window, MINMAXINFO* info);

// Gives |window| the size it was last left at, within its screen. Older
// versions kept no size: then it keeps its own. Sizes are kept from then on.
void RestoreWindowSize(HWND window);

// Keeps |window|'s size, or that it is maximized: its size from before it was
// maximized stays kept. Called as it is resized.
void SaveWindowSize(HWND window);

// Shows |window| as it was left: maximized, or at its own size and place. A
// minimized window is restored.
void ShowWindowAsSaved(HWND window);
