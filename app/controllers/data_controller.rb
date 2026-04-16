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

  def edit
    @member = Member.find(params[:id])
  end

  def update
    @member = Member.includes(:conditions, :medications).find(params[:id])

    if @member.update(member_params)
      flash.now[:notice] = 'Member updated successfully'
      render :show
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def member_params
    params.expect(
      member: %i[first_name last_name date_of_birth gender language
                 phone address_1 address_2 city state zip email]
    )
  end
end
