# frozen_string_literal: true

require "rails_helper"

RSpec.describe WeatherController, type: :controller do
  describe "GET #index" do
    let(:weather_service) { instance_double(WeatherService) }
    let(:span_context) { instance_double("OpenTelemetry::Trace::SpanContext", valid?: true) }
    let(:span) { instance_double("OpenTelemetry::Trace::Span", context: span_context) }

    before do
      allow(WeatherService).to receive(:new).and_return(weather_service)
      allow(controller).to receive(:current_otel_span).and_return(span)
      allow(span).to receive(:set_attribute)
      allow(span).to receive(:status=)
      allow(span).to receive(:add_event)
    end

    it "marks the span as error when the forecast result is not ok" do
      allow(weather_service).to receive(:forecast_for_zip).with("99999").and_return(
        ok: false,
        error: "No location found for zip code 99999."
      )

      get :index, params: { zip_code: "99999" }

      expect(span).to have_received(:set_attribute).with("weather.forecast.ok", false)
      expect(span).to have_received(:set_attribute).with("weather.zip_code", "99999")
      expect(span).to have_received(:set_attribute).with("weather.error_message", "No location found for zip code 99999.")
      expect(span).to have_received(:status=).with(
        satisfy do |status|
          status.code == OpenTelemetry::Trace::Status::ERROR &&
            status.description == "No location found for zip code 99999."
        end
      )
      expect(span).to have_received(:add_event).with(
        "weather.forecast.error",
        attributes: { "message" => "No location found for zip code 99999." }
      )
    end

    it "does not set error status when forecast result is ok" do
      allow(weather_service).to receive(:forecast_for_zip).with("20095").and_return(
        ok: true,
        location: "Hamburg",
        country: "Germany",
        condition: "Clear sky",
        temperature_c: 12.0,
        today_summary: "Mainly clear",
        today_max_c: 15.0,
        today_min_c: 8.0
      )

      get :index, params: { zip_code: "20095" }

      expect(span).not_to have_received(:status=)
    end
  end
end
