# frozen_string_literal: true

if Rails.env.production? && ENV.fetch('TRACE_ENABLED', 'false') == 'true'
  require 'opentelemetry/sdk'
  require 'opentelemetry/instrumentation/all'
  require 'opentelemetry/exporter/otlp'

  OpenTelemetry::SDK.configure do |c|
    c.service_name = 'flash-sale-backend'

    c.add_span_processor(
      OpenTelemetry::SDK::Trace::Export::BatchSpanProcessor.new(
        OpenTelemetry::Exporter::OTLP::Exporter.new,
      ),
    )

    c.use_all
  end
end
