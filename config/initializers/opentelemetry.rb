# frozen_string_literal: true

if ENV.fetch("OTEL_ENABLED", "true") == "true"
  require "opentelemetry/sdk"
  require "opentelemetry/instrumentation/all"
  require "opentelemetry-exporter-otlp"

  OpenTelemetry::SDK.configure do |c|
    c.service_name = ENV.fetch("OTEL_SERVICE_NAME", "sre_project-web")
    c.use_all
  end
end
