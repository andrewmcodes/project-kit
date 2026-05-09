# frozen_string_literal: true

require_relative "snapshot_helper"

RSpec.describe "ruby-script project type", :integration do
  it "generates a complete template-only project tree" do
    with_tmpdir do |root|
      dest = generate_project(type: "ruby-script", name: "my_script", dest_root: root)

      expect(file_tree(dest)).to include(
        ".editorconfig",
        ".github/workflows/ci.yml",
        ".gitignore",
        ".rspec",
        ".simplecov",
        "AGENTS.md",
        "Gemfile",
        "LICENSE",
        "README.md",
        "bin/my_script",
        "lib/my_script.rb",
        "mise.toml",
        "spec/my_script_spec.rb",
        "spec/spec_helper.rb"
      )

      expect(dest.join("mise.toml").read).to include('ruby = "3.4"')
      expect(dest.join("bin/my_script").read).to include("require_relative \"../lib/my_script\"")
      expect(dest.join("lib/my_script.rb").read).to match(/module MyScript/)
      expect(File.stat(dest.join("bin/my_script")).mode & 0o111).not_to eq(0)
    end
  end

  it "skips the github-actions overlay when the capability is disabled" do
    with_tmpdir do |root|
      dest = generate_project(
        type: "ruby-script",
        name: "no_ci",
        dest_root: root,
        capabilities: {"github-actions" => false}
      )

      expect(dest.join(".github/workflows/ci.yml")).not_to exist
    end
  end

  it "passes the doctor check" do
    with_tmpdir do |root|
      dest = generate_project(type: "ruby-script", name: "okay", dest_root: root)
      doctor = ProjectKit::Doctor.new(path: dest.to_s, logger: StringIO.new)
      expect(doctor.call).to be true
    end
  end
end
