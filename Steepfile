# frozen_string_literal: true

# Steep 2 reads inline RBS annotations (`# @rbs`, `#:`) directly from
# Ruby source files — no separate sig/ directory required.
# See https://github.com/soutaro/steep and RBS 4.0 inline syntax.
#
# Inline RBS in RBS 4.0 is experimental and does not yet support some
# patterns (notably `def self.X` singleton methods). We use a lenient
# diagnostic profile so the type checker is informational rather than
# blocking until coverage is complete.

target :lib do
  signature "sig"
  check "lib", inline: true

  library "yaml"
  library "erb"
  library "fileutils"
  library "open3"
  library "shellwords"

  configure_code_diagnostics(Steep::Diagnostic::Ruby.lenient)
end
