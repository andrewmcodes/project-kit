# frozen_string_literal: true

RSpec.describe ProjectKit::CLI do
  describe "help output" do
    it "exposes new, list, and doctor commands" do
      help = capture_stdout { described_class.start(%w[help]) }
      expect(help).to match(/\bnew TYPE NAME\b/)
      expect(help).to match(/\blist\b/)
      expect(help).to match(/\bdoctor\b/)
    end

    it "shows capability flags on `new`" do
      help = capture_stdout { described_class.start(%w[help new]) }
      ProjectKit::Manifest::KNOWN_CAPABILITIES.each do |cap|
        expect(help).to include("--#{cap}")
      end
    end
  end

  def capture_stdout
    original = $stdout
    $stdout = StringIO.new
    yield
    $stdout.string
  ensure
    $stdout = original
  end
end
