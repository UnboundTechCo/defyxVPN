#pragma once

#include "daemon/premium.h"
#include "daemon/service.h"
#include "engine_fixture.h"

namespace defyx_test {

// The service on an engine with a fake core.
struct ServiceFixture : EngineFixture {
  ServiceFixture() { Start(); }

  defyx_cli::Json Ask(const defyx_cli::Json& request) {
    return service.Handle(request);
  }

  defyx_cli::Premium premium{core, account, engine};
  defyx_cli::Service service{engine, settings, premium};
};

}  // namespace defyx_test
