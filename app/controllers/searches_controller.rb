# app/controllers/searches_controller.rb
class SearchesController < ApplicationController
  def show
  end

  def results
    @query = results_params[:q].to_s.strip
    @page = (results_params[:page] || 1).to_i

    if @query.blank?
      @artist = nil
      @songs = []
      @next_page = nil
      return render_results
    end

    result = Genius::Search.new.call(query: @query, page: @page)

    @artist = result.artist
    @songs = result.songs
    @next_page = result.next_page

    render_results
  rescue Genius::Errors::NotFound
    @artist = nil
    @songs = []
    @next_page = nil
    @error = "No artist found for “#{@query}”."
    render_results(status: :not_found)
  rescue Genius::Errors::UpstreamTimeout
    @error = "Genius took too long to respond. Please try again later."
    render_results(status: :gateway_timeout)
  rescue Genius::Errors::UpstreamError => e
    @error = "Error fetching data from Genius. Please try again later."
    logger.warn "Genius UpstreamError: #{e.message}"
    render_results(status: :bad_gateway)
  end

  private

  def render_results(status: :ok)
    respond_to do |format|
      format.turbo_stream
      format.html { render :results, status: status }
    end
  end

  def results_params
    params.permit(:q, :page, :format)
  end
end
