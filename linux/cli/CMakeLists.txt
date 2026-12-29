# The defyx command line and daemon, for Linux without a desktop. It needs no
# GTK and no Flutter: only a C++17 compiler, OpenSSL and nlohmann/json.
#
#   cmake -S linux/cli -B build/cli && cmake --build build/cli
#   ctest --test-dir build/cli
cmake_minimum_required(VERSION 3.16)
project(defyx_cli VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

option(DEFYX_CLI_TESTS "Build the tests" ON)
option(DEFYX_CLI_WERROR "Treat warnings as errors" OFF)

# nlohmann/json from the system (nlohmann-json3-dev), else a pinned download.
find_package(nlohmann_json 3.9 QUIET)
if(NOT nlohmann_json_FOUND)
  include(FetchContent)
  if(POLICY CMP0135)
    cmake_policy(SET CMP0135 NEW)
  endif()
  FetchContent_Declare(json
    URL https://github.com/nlohmann/json/releases/download/v3.11.3/json.tar.xz
    URL_HASH SHA256=d6c65aca6b1ed68e7a182f4757257b107ae403032760ed6ef121c9d55e81757d)
  FetchContent_MakeAvailable(json)
endif()
# The bridge's gateway handshake uses HMAC-SHA256.
find_package(OpenSSL REQUIRED)
find_package(Threads REQUIRED)

set(GENERATED_DIR "${CMAKE_CURRENT_BINARY_DIR}/generated")
# The CLI never runs the gateway handshake (the Linux core has none), so it
# carries no key.
file(WRITE "${GENERATED_DIR}/linux_key_generated.h"
  "#pragma once\nstatic const char kLinuxGatewayKey[] = \"\";\n")

# The Linux app's own bridge to the core library, shared as it is. Its
# network-change file is core_network.cpp in older trees, core_notes.cpp in
# newer ones.
set(RUNNER_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../runner")
set(BRIDGE_SOURCES "${RUNNER_DIR}/defyx_core.cpp" "${RUNNER_DIR}/core_moves.cpp")
foreach(_part core_notes core_network)
  if(EXISTS "${RUNNER_DIR}/${_part}.cpp")
    list(APPEND BRIDGE_SOURCES "${RUNNER_DIR}/${_part}.cpp")
  endif()
endforeach()
add_library(defyx_bridge STATIC ${BRIDGE_SOURCES})
target_include_directories(defyx_bridge PUBLIC "${RUNNER_DIR}" "${GENERATED_DIR}")
target_link_libraries(defyx_bridge PUBLIC OpenSSL::Crypto ${CMAKE_DL_LIBS})

add_library(defyx_cli_lib STATIC
  src/app/args.cpp
  src/app/cli.cpp
  src/app/printer.cpp
  src/app/prompt.cpp
  src/app/requests.cpp
  src/app/usage.cpp
  src/common/files.cpp
  src/common/log.cpp
  src/common/paths.cpp
  src/common/task_queue.cpp
  src/core/dx_core.cpp
  src/daemon/daemon.cpp
  src/daemon/premium.cpp
  src/daemon/service.cpp
  src/daemon/service_methods.cpp
  src/engine/account.cpp
  src/engine/engine.cpp
  src/engine/engine_events.cpp
  src/engine/flowline_store.cpp
  src/engine/methods.cpp
  src/engine/progress.cpp
  src/engine/settings.cpp
  src/engine/status.cpp
  src/ipc/control_socket.cpp
  src/ipc/listener.cpp)
target_include_directories(defyx_cli_lib PUBLIC src)
target_compile_definitions(defyx_cli_lib PUBLIC
  DEFYX_CLI_VERSION="${PROJECT_VERSION}")
target_compile_options(defyx_cli_lib PRIVATE -Wall -Wextra -Wpedantic
  $<$<BOOL:${DEFYX_CLI_WERROR}>:-Werror>)
target_link_libraries(defyx_cli_lib PUBLIC
  defyx_bridge nlohmann_json::nlohmann_json Threads::Threads)

add_executable(defyx src/main.cpp)
target_link_libraries(defyx PRIVATE defyx_cli_lib)
install(TARGETS defyx RUNTIME DESTINATION bin)

if(DEFYX_CLI_TESTS)
  enable_testing()
  add_executable(defyx_cli_tests
    tests/test_main.cpp
    tests/account_test.cpp
    tests/args_test.cpp
    tests/control_socket_test.cpp
    tests/engine_test.cpp
    tests/engine_tunnel_test.cpp
    tests/flowline_store_test.cpp
    tests/methods_test.cpp
    tests/printer_test.cpp
    tests/progress_test.cpp
    tests/service_test.cpp
    tests/settings_test.cpp)
  target_include_directories(defyx_cli_tests PRIVATE tests)
  target_compile_options(defyx_cli_tests PRIVATE -Wall -Wextra
    $<$<BOOL:${DEFYX_CLI_WERROR}>:-Werror>)
  target_link_libraries(defyx_cli_tests PRIVATE defyx_cli_lib)
  add_test(NAME defyx_cli_tests COMMAND defyx_cli_tests)
endif()
