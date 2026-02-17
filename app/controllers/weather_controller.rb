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
  end
end
