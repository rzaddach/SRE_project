# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Weather", type: :request do
  describe "GET /" do
    let(:weather_service) { instance_double(WeatherService) }

    before do
      allow(WeatherService).to receive(:new).and_return(weather_service)
      allow(weather_service).to receive(:forecast_for_hamburg)
      allow(weather_service).to receive(:forecast_for_zip)
    end

    it "shows the Hamburg forecast by default" do
      allow(weather_service).to receive(:forecast_for_hamburg).and_return(
        ok: true,
        location: "Hamburg",
        country: "Germany",
        condition: "Partly cloudy",
        temperature_c: 8.3,
        today_summary: "Overcast",
        today_max_c: 10.0,
        today_min_c: 5.0
      )

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Weather Forecast")
      expect(response.body).to include("Hamburg, Germany")
      expect(response.body).to include("Partly cloudy")
      expect(response.body).to include("8.3 C")
      expect(response.body).to include("name=\"zip_code\"")
      expect(weather_service).to have_received(:forecast_for_hamburg)
      expect(weather_service).not_to have_received(:forecast_for_zip)
    end

    it "shows forecast for zip-code search" do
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

      get root_path, params: { zip_code: "20095" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Hamburg, Germany")
      expect(response.body).to include("Clear sky")
      expect(response.body).to include("value=\"20095\"")
      expect(weather_service).to have_received(:forecast_for_zip).with("20095")
      expect(weather_service).not_to have_received(:forecast_for_hamburg)
    end

    it "shows a user-friendly error when zip lookup fails" do
      allow(weather_service).to receive(:forecast_for_zip).with("99999").and_return(
        ok: false,
        error: "No location found for zip code 99999."
      )

      get root_path, params: { zip_code: "99999" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Unable to load forecast")
      expect(response.body).to include("No location found for zip code 99999.")
      expect(weather_service).to have_received(:forecast_for_zip).with("99999")
    end
  end
end
