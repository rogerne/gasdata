require "faraday"
require "json"

class NationalGasApiClient
  class ApiError < StandardError; end

  BASE_URL = "https://api.nationalgas.com/operationaldata/v1/"

  def fetch_catalogue
    response = connection.get("publications/catalogue")

    unless response.success?
      raise ApiError, "Catalogue request failed with HTTP #{response.status}"
    end

    JSON.parse(response.body)
  rescue JSON::ParserError
    raise ApiError, "Catalogue response was not valid JSON"
  end

  def fetch_gasday(publication_id:, from_date:, to_date:, latest_value: "Y")
    body = {
      fromDate: from_date,
      toDate: to_date,
      publicationIds: [publication_id],
      latestValue: latest_value
    }

    response = connection.post("publications/gasday") do |request|
      request.headers["Content-Type"] = "application/json"
      request.headers["Accept"] = "application/json"
      request.body = body.to_json
    end

    unless response.success?
      raise ApiError, "Gas day request failed with HTTP #{response.status}: #{response.body}"
    end

    JSON.parse(response.body)
  rescue JSON::ParserError
    raise ApiError, "Gas day response was not valid JSON"
  end

  private

  def connection
    Faraday.new(url: BASE_URL) do |faraday|
      faraday.headers["Accept"] = "application/json"
      faraday.adapter Faraday.default_adapter
    end
  end
end