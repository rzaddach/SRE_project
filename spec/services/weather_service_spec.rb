# frozen_string_literal: true

require "rails_helper"

RSpec.describe WeatherService do
  subject(:service) { described_class.new }

  describe "#forecast_for_hamburg" do
    let(:geocoding_body) do
      {
        results: [
          {
            name: "Hamburg",
            country: "Germany",
            latitude: 53.5503,
            longitude: 10.0007
          }
        ]
      }.to_json
    end

    let(:forecast_body) do
      {
        current: {
          temperature_2m: 8.3,
          weather_code: 2
        },
        daily: {
          weather_code: [ 3 ],
          temperature_2m_max: [ 10.0 ],
          temperature_2m_min: [ 5.0 ]
        }
      }.to_json
    end

    it "returns a parsed forecast for Hamburg" do
      geocoding_response = instance_double("Net::HTTPResponse", code: "200", body: geocoding_body)
      forecast_response = instance_double("Net::HTTPResponse", code: "200", body: forecast_body)
      allow(Net::HTTP).to receive(:get_response).and_return(geocoding_response, forecast_response)

      result = service.forecast_for_hamburg

      expect(result).to include(
        ok: true,
        location: "Hamburg",
        country: "Germany",
        condition: "Partly cloudy",
        temperature_c: 8.3,
        today_summary: "Overcast",
        today_max_c: 10.0,
        today_min_c: 5.0
      )
    end

    it "returns a friendly error if geocoding has no result" do
      geocoding_response = instance_double("Net::HTTPResponse", code: "200", body: { results: [] }.to_json)
      allow(Net::HTTP).to receive(:get_response).and_return(geocoding_response)

      result = service.forecast_for_hamburg

      expect(result).to eq(ok: false, error: "No location data found for Hamburg")
    end

    it "returns a generic error on unexpected failures" do
      allow(Net::HTTP).to receive(:get_response).and_raise(StandardError)

      result = service.forecast_for_hamburg

      expect(result).to eq(
        ok: false,
        error: "Weather forecast is currently unavailable. Please try again later."
      )
    end

    it "returns a friendly error when geocoding endpoint fails" do
      geocoding_response = instance_double("Net::HTTPResponse", code: "503", body: "{}")
      allow(Net::HTTP).to receive(:get_response).and_return(geocoding_response)

      result = service.forecast_for_hamburg

      expect(result).to eq(
        ok: false,
        error: "Weather service returned an unexpected response"
      )
    end

    it "falls back to unknown weather text for unmapped weather codes" do
      geocoding_response = instance_double("Net::HTTPResponse", code: "200", body: geocoding_body)
      unknown_code_forecast = {
        current: {
          temperature_2m: 7.0,
          weather_code: 999
        },
        daily: {
          weather_code: [ 999 ],
          temperature_2m_max: [ 9.0 ],
          temperature_2m_min: [ 4.0 ]
        }
      }.to_json
      forecast_response = instance_double("Net::HTTPResponse", code: "200", body: unknown_code_forecast)
      allow(Net::HTTP).to receive(:get_response).and_return(geocoding_response, forecast_response)

      result = service.forecast_for_hamburg

      expect(result).to include(
        ok: true,
        condition: "Unknown weather",
        today_summary: "Unknown weather"
      )
    end
  end
end
