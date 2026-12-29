#include "engine/progress.h"
#include "test.h"

using defyx_cli::CoreEvent;
using defyx_cli::ParseProgress;

TEST(ProgressEventsAreReadByTheirLine) {
  EXPECT(ParseProgress("Data: VPN connected").event == CoreEvent::kConnected);
  EXPECT(ParseProgress("Data: VPN connecting").event ==
         CoreEvent::kConnecting);
  EXPECT(ParseProgress("Data: VPN failed").event == CoreEvent::kFailed);
  EXPECT(ParseProgress("Data: VPN group failed").event ==
         CoreEvent::kGroupFailed);
  EXPECT(ParseProgress("Data: VPN cancelled").event == CoreEvent::kCancelled);
  EXPECT(ParseProgress("Data: VPN stopped").event == CoreEvent::kStopped);
  EXPECT(ParseProgress("Data: Token expired").event ==
         CoreEvent::kTokenExpired);
}

TEST(ProgressValuesComeAfterTheirPrefix) {
  const auto label = ParseProgress("Data: Config label: Defyx Fast");
  EXPECT(label.event == CoreEvent::kMethod);
  EXPECT_EQ(label.text, std::string("Defyx Fast"));
  const auto step = ParseProgress("Data: Config index: 3");
  EXPECT(step.event == CoreEvent::kStep);
  EXPECT_EQ(step.number, 3);
  const auto steps = ParseProgress("Data: Config Numbers: 7");
  EXPECT(steps.event == CoreEvent::kSteps);
  EXPECT_EQ(steps.number, 7);
}

TEST(OtherLinesAreNoEvent) {
  EXPECT(ParseProgress("").event == CoreEvent::kNone);
  EXPECT(ParseProgress("Data: Firebase something").event == CoreEvent::kNone);
  EXPECT(ParseProgress("level=info msg=VPN connected").event ==
         CoreEvent::kNone);
}
