class MemberSearchQuery
  def initialize(scope = Member.all, params: {})
    @scope = scope
    @params = params
  end

  def call
    scope = @scope
    scope = search(scope)
    scope = filter_gender(scope)
    scope = filter_state(scope)
    scope = filter_phone(scope)
    scope = filter_dob_range(scope)
    scope = filter_date_loaded_range(scope)
    scope.order(created_at: :desc)
  end

  private

  def search(scope)
    term = @params[:search].to_s.strip
    return scope if term.empty?

    scope.where(
      'member_id ILIKE :term OR first_name ILIKE :term OR last_name ILIKE :term',
      term: "%#{term}%"
    )
  end

  def filter_gender(scope)
    gender = @params[:gender].to_s.strip
    return scope if gender.empty?

    scope.where(gender: gender)
  end

  def filter_state(scope)
    state = @params[:state].to_s.strip
    return scope if state.empty?

    scope.where(state: state)
  end

  def filter_phone(scope)
    phone = @params[:phone].to_s.strip
    return scope if phone.empty?

    scope.where('phone ILIKE :term', term: "%#{phone}%")
  end

  def filter_dob_range(scope)
    scope = scope.where(date_of_birth: @params[:dob_from]..) if @params[:dob_from].present?
    scope = scope.where(date_of_birth: ..@params[:dob_to]) if @params[:dob_to].present?
    scope
  end

  def filter_date_loaded_range(scope)
    scope = scope.where(members: { created_at: @params[:loaded_from].. }) if @params[:loaded_from].present?
    if @params[:loaded_to].present?
      loaded_to = Date.parse(@params[:loaded_to]) + 1.day
      scope = scope.where(members: { created_at: ..loaded_to })
    end
    scope
  rescue Date::Error
    scope
  end
end
