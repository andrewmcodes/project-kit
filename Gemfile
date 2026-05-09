source "https://rubygems.org"

gemspec

group :development, :test do
  gem "rake", "~> 13.0"
  gem "rspec", "~> 3.13"
  gem "standard", "~> 1.40"

  # Types: RBS 4.x with inline annotations checked by Steep 2.x.
  # Steep 2 reads `# @rbs` / `#:` comments natively — no rbs-inline needed.
  gem "rbs", "~> 4.0"
  gem "steep", "~> 2.0"

  # Documentation: YARD generates HTML docs from method docstrings.
  gem "yard", "~> 0.9"
end
