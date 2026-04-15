class UploadedFileQuery
  SORTABLE_COLUMNS = %w[file_name file_type uploaded_at status].freeze
  DEFAULT_SORT = 'uploaded_at'.freeze
  DEFAULT_DIRECTION = 'desc'.freeze

  def initialize(scope = UploadedFile.all, params: {})
    @scope = scope
    @params = params
  end

  def call
    scope = search(@scope)
    sorted(scope)
  end

  private

  def search(scope)
    term = @params[:search].to_s.strip
    return scope if term.empty?

    by_name = scope.where('file_name ILIKE ?', "%#{term}%")
    enum_scope = search_enums(scope, term.downcase)
    enum_scope ? by_name.or(enum_scope) : by_name
  end

  def search_enums(scope, term)
    status_matches = UploadedFile.statuses.keys.select { |k| k.include?(term) }
    type_matches = UploadedFile.file_types.keys.select { |k| k.include?(term) }
    scopes = []
    scopes << scope.where(status: status_matches) if status_matches.any?
    scopes << scope.where(file_type: type_matches) if type_matches.any?
    scopes.reduce(:or)
  end

  def sorted(scope)
    column = SORTABLE_COLUMNS.include?(@params[:sort]) ? @params[:sort] : DEFAULT_SORT
    direction = @params[:direction] == 'asc' ? 'asc' : DEFAULT_DIRECTION
    scope.order(column => direction)
  end
end
