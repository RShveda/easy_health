class MemberSearchQuery
  def initialize(scope = Member.all, params: {})
    @scope = scope
    @params = params
  end

  def call
    scope = @scope
    scope = search(scope)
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
end
