// Runs the script inside action.yml the way the runner does, with made-up
// secrets.   node --test .github/actions/create-env/create_env.test.mjs
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

const actionDir = path.dirname(fileURLToPath(import.meta.url));

// Same shape as GitHub's toJson().
const toJson = (value) => JSON.stringify(value, null, 2);

function actionScript(inputs) {
  const action = fs.readFileSync(path.join(actionDir, "action.yml"), "utf8");
  return action
    .split("      run: |\n")[1]
    .replace(/^ {8}/gm, "")
    .replace(/\$\{\{ inputs\.(\w+) \}\}/g, (_, name) => inputs[name]);
}

function createEnv(t, { secrets, vars = {}, osName = "linux" }) {
  const work = fs.mkdtempSync(path.join(os.tmpdir(), "create-env-test-"));
  t.after(() => fs.rmSync(work, { recursive: true, force: true }));
  const runnerTemp = path.join(work, "temp");
  fs.mkdirSync(runnerTemp);
  const script = path.join(work, "step.sh");
  fs.writeFileSync(
    script,
    actionScript({
      secret_blob: toJson(secrets),
      var_blob: toJson(vars),
      os_name: osName,
    }),
  );

  const result = spawnSync(
    "bash",
    ["--noprofile", "--norc", "-e", "-o", "pipefail", script],
    {
      cwd: work,
      encoding: "utf8",
      env: {
        ...process.env,
        RUNNER_TEMP: runnerTemp,
        GITHUB_ACTION_PATH: actionDir,
        GITHUB_REPOSITORY: "owner/repo",
      },
    },
  );
  assert.equal(result.status, 0, result.stderr);
  return {
    env: fs.readFileSync(path.join(work, ".env"), "utf8").split("\n"),
    leftovers: fs.readdirSync(runnerTemp),
  };
}

test("secrets over Linux's 128 KB variable limit still give a .env", (t) => {
  const { env } = createEnv(t, {
    secrets: { API_BASE_URL: "https://api.test", CERT: "A".repeat(300_000) },
    vars: { LINK_APP_STORE: "https://store.test" },
  });
  assert.ok(env.includes("API_BASE_URL=https://api.test"));
  assert.ok(env.includes("LINK_APP_STORE=https://store.test"));
  assert.ok(env.includes("LINK_GITHUB=https://github.com/owner/repo"));
});

test("quotes, dollars and line breaks in secrets are kept as they are", (t) => {
  const { env } = createEnv(t, {
    secrets: { API_BASE_URL: "it's $HOME `id` \\n", KEY: "line 1\nline 2" },
  });
  assert.ok(env.includes("API_BASE_URL=it's $HOME `id` \\n"));
});

test("the files with the secrets are removed", (t) => {
  const { leftovers } = createEnv(t, { secrets: { API_BASE_URL: "x" } });
  assert.deepEqual(leftovers, []);
});

test("Windows leaves out the mobile ad and Firebase keys", (t) => {
  const { env } = createEnv(t, {
    secrets: { ANDROID_AD_APP_ID: "ad", FIREBASE_PROJECT_ID: "project" },
    osName: "windows",
  });
  assert.ok(env.includes("FIREBASE_PROJECT_ID=project"));
  assert.ok(!env.some((line) => line.startsWith("ANDROID_AD_APP_ID")));
});
