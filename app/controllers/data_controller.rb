class DataController < ApplicationController
  include Pagy::Backend

  def index
    @active_tab = 'data'
    scope = MemberSearchQuery.new(params:).call
    @pagy, @members = pagy(scope, limit: 25)
  end

  def show
    @member = Member.includes(:conditions, :medications).find(params[:id])
  end
end
