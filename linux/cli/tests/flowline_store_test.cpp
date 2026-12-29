#include "engine/flowline_store.h"
#include "fake_core.h"
#include "test.h"

using defyx_cli::FlowLineStore;

TEST(AFlowLinesMethodsAreKept) {
  const std::string path = defyx_test::TempDir() + "/flowline.json";
  {
    FlowLineStore store(path);
    EXPECT(store.Methods().empty());
    EXPECT(store.Keep(defyx_test::SampleFlowLine(), 77));
  }
  FlowLineStore store(path);
  EXPECT_EQ(store.Methods().size(), 3u);
  EXPECT_EQ(store.FetchedAt(), 77LL);
}

TEST(APayloadWithoutMethodsNeverReplacesAGoodList) {
  FlowLineStore store(defyx_test::TempDir() + "/flowline.json");
  EXPECT(store.Keep(defyx_test::SampleFlowLine(), 1));
  EXPECT(!store.Keep("{}", 2));
  EXPECT(!store.Keep(R"({"flowLine": []})", 2));
  EXPECT(!store.Keep("not json", 2));
  EXPECT(!store.Keep("", 2));
  EXPECT_EQ(store.Methods().size(), 3u);
  EXPECT_EQ(store.FetchedAt(), 1LL);
}

TEST(SigningOutDropsTheAccountsMethods) {
  FlowLineStore store(defyx_test::TempDir() + "/flowline.json");
  store.Keep(defyx_test::SampleFlowLine(), 1);
  store.DropAccountMethods();
  EXPECT_EQ(store.Methods().size(), 2u);
}
