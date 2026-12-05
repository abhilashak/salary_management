class ApplicationController < ActionController::API
  rate_limit to: 50,
             within: 1.minute,
             with: -> { head :too_many_requests }

  DEFAULT_LIMIT = 25
  MAX_LIMIT = 100

  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  private

  def record_not_found
    render json: { error: "Record not found" }, status: :not_found
  end

  def limit
    value = params[:limit].to_i

    return DEFAULT_LIMIT if value <= 0

    [ value, MAX_LIMIT ].min
  end

  def offset
    value = params[:offset].to_i

    [ value, 0 ].max
  end
end
