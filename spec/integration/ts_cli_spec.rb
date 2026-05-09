# frozen_string_literal: true

require "json"

require_relative "snapshot_helper"

RSpec.describe "ts-cli project type", :integration do
  it "generates a complete TypeScript CLI scaffold" do
    with_tmpdir do |root|
      dest = generate_project(type: "ts-cli", name: "color-tool", dest_root: root)

      expect(file_tree(dest)).to include(
        ".editorconfig",
        ".github/workflows/ci.yml",
        ".gitignore",
        "AGENTS.md",
        "LICENSE",
        "README.md",
        "bin/color-tool.js",
        "eslint.config.js",
        "mise.toml",
        "package.json",
        "src/cli.ts",
        "src/index.test.ts",
        "src/index.ts",
        "tsconfig.json",
        "vitest.config.ts"
      )

      pkg = JSON.parse(dest.join("package.json").read)
      expect(pkg["name"]).to eq("color-tool")
      expect(pkg["bin"]).to eq({"color-tool" => "./bin/color-tool.js"})

      expect(dest.join("mise.toml").read).to include("pnpm =")
      expect(dest.join("src/index.ts").read).to include("Hello from color-tool")
    end
  end

  it "passes the doctor check" do
    with_tmpdir do |root|
      dest = generate_project(type: "ts-cli", name: "okay", dest_root: root)
      doctor = ProjectKit::Doctor.new(path: dest.to_s, logger: StringIO.new)
      expect(doctor.call).to be true
    end
  end
end
