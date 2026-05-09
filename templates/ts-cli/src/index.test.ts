import { describe, expect, it, vi } from "vitest";
import { run } from "./index.js";

describe("run", () => {
  it("returns exit code 0", () => {
    const spy = vi.spyOn(console, "log").mockImplementation(() => {});
    expect(run({ args: ["foo"] })).toBe(0);
    spy.mockRestore();
  });
});
