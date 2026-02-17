# frozen_string_literal: true

require "json"
require "net/http"

class WeatherService
  class ApiError < StandardError; end

  GERMAN_ZIP_CODE_REGEX = /\A\d{5}\z/

  WEATHER_CODE_MAP = {
    0 => "Clear sky",
    1 => "Mainly clear",
    2 => "Partly cloudy",
    3 => "Overcast",
    45 => "Fog",
    48 => "Depositing rime fog",
    51 => "Light drizzle",
    53 => "Moderate drizzle",
    55 => "Dense drizzle",
    61 => "Slight rain",
    63 => "Moderate rain",
    65 => "Heavy rain",
    71 => "Slight snow",
    73 => "Moderate snow",
    75 => "Heavy snow",
    80 => "Slight rain showers",
    81 => "Moderate rain showers",
    82 => "Violent rain showers",
    95 => "Thunderstorm"
  }.freeze

  def forecast_for_hamburg
    forecast_for_city(name: "Hamburg", country_code: "DE", not_found_message: "No location data found for Hamburg")
  end

  def forecast_for_zip(zip_code)
    normalized_zip = zip_code.to_s.strip
    unless normalized_zip.match?(GERMAN_ZIP_CODE_REGEX)
      return error_result("Please enter a valid German zip code (5 digits).")
    end

    forecast_for_city(
      name: normalized_zip,
      country_code: "DE",
      not_found_message: "No location found for zip code #{normalized_zip}."
    )
  end

  private

  def forecast_for_city(name:, country_code:, not_found_message:)
    geocoding = fetch_json(geocoding_uri(name: name, country_code: country_code))
    city = geocoding.fetch("results", []).first
    raise ApiError, not_found_message if city.nil?

    forecast = fetch_json(forecast_uri(latitude: city.fetch("latitude"), longitude: city.fetch("longitude")))
    current = forecast.fetch("current")
    daily = forecast.fetch("daily")

    {
      ok: true,
      location: city.fetch("name"),
      country: city.fetch("country"),
      condition: weather_description(current["weather_code"]),
      temperature_c: current["temperature_2m"],
      today_max_c: daily.fetch("temperature_2m_max").first,
      today_min_c: daily.fetch("temperature_2m_min").first,
      today_summary: weather_description(daily.fetch("weather_code").first)
    }
  rescue KeyError, ApiError => e
    error_result(e.message)
  rescue StandardError
    error_result("Weather forecast is currently unavailable. Please try again later.")
  end

  def geocoding_uri(name:, country_code:)
    query = URI.encode_www_form(
      name: name,
      count: 1,
      language: "en",
      format: "json",
      countryCode: country_code
    )
    URI("https://geocoding-api.open-meteo.com/v1/search?#{query}")
  end

  def forecast_uri(latitude:, longitude:)
    query = URI.encode_www_form(
      latitude: latitude,
      longitude: longitude,
      current: "temperature_2m,weather_code",
      daily: "weather_code,temperature_2m_max,temperature_2m_min",
      timezone: "auto",
      forecast_days: 1
    )

    URI("https://api.open-meteo.com/v1/forecast?#{query}")
  end

  def fetch_json(uri)
    response = Net::HTTP.get_response(uri)
    raise ApiError, "Weather service returned an unexpected response" unless response.code == "200"

    JSON.parse(response.body)
  end

  def weather_description(code)
    WEATHER_CODE_MAP.fetch(code.to_i, "Unknown weather")
  end

  def error_result(message)
    {
      ok: false,
      error: message
    }
  end
end
