# frozen_string_literal: true

class WeatherController < ApplicationController
  def index
    @forecast = WeatherService.new.forecast_for_hamburg
  end
end
