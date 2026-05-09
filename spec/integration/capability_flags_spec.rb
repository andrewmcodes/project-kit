# frozen_string_literal: true

require_relative "snapshot_helper"

RSpec.describe "capability flags", :integration do
  describe "--no-mise" do
    it "skips mise.toml generation across project types" do
      with_tmpdir do |root|
        %w[ruby-script ts-cli].each do |type|
          dest = generate_project(
            type: type,
            name: "no_mise_#{type.tr("-", "_")}",
            dest_root: root,
            capabilities: {"mise" => false}
          )
          expect(dest.join("mise.toml")).not_to exist, "expected no mise.toml for #{type}"
        end
      end
    end

    it "still passes the doctor check (since doctor no longer requires mise.toml)" do
      with_tmpdir do |root|
        dest = generate_project(
          type: "ruby-script",
          name: "still_ok",
          dest_root: root,
          capabilities: {"mise" => false}
        )
        doctor = ProjectKit::Doctor.new(path: dest.to_s, logger: StringIO.new)
        expect(doctor.call).to be true
      end
    end
  end

  describe "--no-coverage" do
    it "omits the coverage overlay" do
      with_tmpdir do |root|
        dest = generate_project(
          type: "ruby-script",
          name: "no_cov",
          dest_root: root,
          capabilities: {"coverage" => false}
        )
        expect(dest.join(".simplecov")).not_to exist
      end
    end
  end
end
