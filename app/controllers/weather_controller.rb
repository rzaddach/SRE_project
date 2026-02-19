# frozen_string_literal: true

class WeatherController < ApplicationController
  def index
    weather_service = WeatherService.new
    @zip_code = params[:zip_code].to_s.strip

    @forecast = if params.key?(:zip_code)
      weather_service.forecast_for_zip(@zip_code)
    else
      weather_service.forecast_for_hamburg
    end

    annotate_span_for_forecast_result
  end

  private

  def annotate_span_for_forecast_result
    return if @forecast[:ok]

    span = current_otel_span
    return unless span.context.valid?

    error_message = @forecast[:error].to_s

    span.set_attribute("weather.forecast.ok", false)
    span.set_attribute("weather.zip_code", @zip_code) if @zip_code.present?
    span.set_attribute("weather.error_message", error_message) if error_message.present?
    span.status = OpenTelemetry::Trace::Status.error(error_message)
    span.add_event("weather.forecast.error", attributes: { "message" => error_message }) if error_message.present?
  rescue StandardError
    nil
  end

  def current_otel_span
    OpenTelemetry::Trace.current_span
  end
end
