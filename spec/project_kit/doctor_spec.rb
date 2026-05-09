# frozen_string_literal: true

require "stringio"

RSpec.describe ProjectKit::Doctor do
  describe "#call" do
    it "returns true and logs ok when all baseline files exist" do
      with_tmpdir do |dir|
        ProjectKit::Doctor::BASELINE_FILES.each do |file|
          dir.join(file).write("")
        end

        io = StringIO.new
        doctor = described_class.new(path: dir.to_s, logger: io)

        expect(doctor.call).to be true
        expect(io.string).to include("ok: #{File.expand_path(dir.to_s)}")
      end
    end

    it "returns false and names each missing file when files are absent" do
      with_tmpdir do |dir|
        present = ProjectKit::Doctor::BASELINE_FILES.first
        missing = ProjectKit::Doctor::BASELINE_FILES[1..]
        dir.join(present).write("")

        io = StringIO.new
        doctor = described_class.new(path: dir.to_s, logger: io)

        expect(doctor.call).to be false
        expect(io.string).to include("missing in #{File.expand_path(dir.to_s)}:")
        missing.each do |file|
          expect(io.string).to include("- #{file}")
        end
        expect(io.string).not_to include("- #{present}")
      end
    end

    it "returns false and reports the path itself when the path does not exist" do
      with_tmpdir do |dir|
        missing_path = dir.join("does-not-exist")
        io = StringIO.new
        doctor = described_class.new(path: missing_path.to_s, logger: io)

        expect(doctor.call).to be false
        expect(io.string).to include("path does not exist: #{File.expand_path(missing_path.to_s)}")
        expect(io.string).not_to include("missing in")
      end
    end

    it "writes log output via puts on the supplied logger" do
      with_tmpdir do |dir|
        io = StringIO.new
        doctor = described_class.new(path: dir.to_s, logger: io)

        doctor.call

        expect(io.string).not_to be_empty
        expect(io.string).to end_with("\n")
      end
    end
  end
end
