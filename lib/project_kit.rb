# frozen_string_literal: true

require_relative "project_kit/version"

module ProjectKit
  class Error < StandardError; end
  class ManifestError < Error; end
  class ValidationError < Error; end
  class InitializerError < Error; end
  class PatcherError < Error; end

  ROOT = File.expand_path("..", __dir__)
  MANIFESTS_DIR = File.join(ROOT, "manifests")
  TEMPLATES_DIR = File.join(ROOT, "templates")

  autoload :CLI, "project_kit/cli"
  autoload :Manifest, "project_kit/manifest"
  autoload :Context, "project_kit/context"
  autoload :Generator, "project_kit/generator"
  autoload :Initializer, "project_kit/initializer"
  autoload :TemplatePipeline, "project_kit/template_pipeline"
  autoload :Renderer, "project_kit/renderer"
  autoload :MiseWriter, "project_kit/mise_writer"
  autoload :PatchPipeline, "project_kit/patch_pipeline"
  autoload :Patchers, "project_kit/patchers"
  autoload :Doctor, "project_kit/doctor"
end
