import assert from "node:assert/strict";
import test from "node:test";
import {
  mountedPairValidatorBaseline,
  sameMountedAppIdentity,
  sameMountedInstrumentation,
} from "./operator-investigation-pair.js";

const baselineHelper = {
  sha256: mountedPairValidatorBaseline.sha256,
  bytes: mountedPairValidatorBaseline.bytes,
};

const digest = (character: string) => character.repeat(64);

function app(overrides: Record<string, unknown> = {}) {
  return {
    pid: 14_047,
    port: 4012,
    url: "http://127.0.0.1:4012",
    checkout: "/old/temporary/worktree",
    cwd: "/old/temporary/worktree/examples/threadline_phoenix",
    dbHost: "127.0.0.1",
    dbPort: 60456,
    pgSystemId: "7708520804112449635",
    ...overrides,
  };
}

function instrumentation(
  helper: { sha256: string; bytes: number },
  overrides: Record<string, { sha256: string; bytes: number }> = {},
) {
  return {
    files: {
      "e2e/tests/operator-earned-flows.spec.ts": { sha256: digest("1"), bytes: 9_000 },
      "e2e/support/operator-investigation-pair.ts": helper,
      "e2e/support/operator-investigation-pair.test.ts": { sha256: digest("2"), bytes: 24_000 },
      ...overrides,
    },
  };
}

test("mounted pair identity accepts a restarted app and a different source checkout", () => {
  assert.equal(sameMountedAppIdentity(
    app(),
    app({
      pid: 49_680,
      checkout: "/current/repository",
      cwd: "/current/repository/examples/threadline_phoenix",
    }),
  ), true);
});

test("mounted pair identity still requires the same loopback URL, port and database cluster", () => {
  const before = app();
  for (const changed of [
    app({ url: "http://127.0.0.1:4013", port: 4013 }),
    app({ port: 4013 }),
    app({ url: "http://example.test:4012" }),
    app({ dbHost: "db.example.test" }),
    app({ dbPort: 60457 }),
    app({ pgSystemId: "7708520804112449636" }),
  ]) {
    assert.equal(sameMountedAppIdentity(before, changed), false);
  }
});

test("mounted pair permits only the recorded old-to-current helper hash transition", () => {
  const currentHelper = { sha256: digest("a"), bytes: 145_000 };
  assert.equal(sameMountedInstrumentation(
    instrumentation(baselineHelper),
    instrumentation(currentHelper),
  ), true);

  assert.equal(sameMountedInstrumentation(
    instrumentation(baselineHelper),
    instrumentation(baselineHelper),
  ), true, "an unchanged instrumentation inventory remains valid");

  assert.equal(sameMountedInstrumentation(
    instrumentation({ sha256: digest("b"), bytes: baselineHelper.bytes }),
    instrumentation(currentHelper),
  ), false, "the before helper must match the immutable P1 hash");

  assert.equal(sameMountedInstrumentation(
    instrumentation(baselineHelper),
    instrumentation(currentHelper, {
      "e2e/tests/operator-earned-flows.spec.ts": { sha256: digest("3"), bytes: 9_000 },
    }),
  ), false, "unrelated capture instrumentation remains byte-identical");

  assert.equal(sameMountedInstrumentation(
    instrumentation(baselineHelper),
    instrumentation(currentHelper, {
      "e2e/support/operator-investigation-pair.test.ts": { sha256: digest("4"), bytes: 24_000 },
    }),
  ), false, "the captured pair contract test source remains byte-identical");
});
