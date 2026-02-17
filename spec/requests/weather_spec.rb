# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Weather", type: :request do
  describe "GET /" do
    it "shows the Hamburg forecast" do
      weather_service = instance_double(WeatherService)
      allow(WeatherService).to receive(:new).and_return(weather_service)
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
      expect(response.body).to include("Hamburg Weather Forecast")
      expect(response.body).to include("Hamburg, Germany")
      expect(response.body).to include("Partly cloudy")
      expect(response.body).to include("8.3 C")
    end

    it "shows a user-friendly error when forecast loading fails" do
      weather_service = instance_double(WeatherService)
      allow(WeatherService).to receive(:new).and_return(weather_service)
      allow(weather_service).to receive(:forecast_for_hamburg).and_return(
        ok: false,
        error: "Weather forecast is currently unavailable. Please try again later."
      )

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Unable to load forecast")
      expect(response.body).to include("Weather forecast is currently unavailable")
    end
  end
end
