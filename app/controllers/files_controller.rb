class FilesController < ApplicationController
  include Pagy::Backend

  ALLOWED_FILE_TYPES = %w[members conditions medications].freeze
  MAX_FILE_SIZE = 50.megabytes

  def index
    @active_tab = 'files'
    scope = UploadedFileQuery.new(params:).call
    @pagy, @uploaded_files = pagy(scope.includes(:import_errors), limit: 25)
  end

  def create
    @active_tab = 'files'
    return missing_params_error unless upload_params_valid?

    file_type = params[:file_type].downcase
    return render_error('Invalid file type') unless ALLOWED_FILE_TYPES.include?(file_type)
    return render_error('File too large (max 50 MB)') if params[:file].size > MAX_FILE_SIZE
    return render_error('Invalid file format. Please upload a CSV file.') unless csv_file?

    header_error = validate_headers(file_type)
    return render_error(header_error) if header_error

    dispatch_async(file_type)
  end

  def progress
    uploaded_file = UploadedFile.find(params[:id])
    render json: {
      status: uploaded_file.status,
      progress: uploaded_file.progress_percentage,
      total_rows: uploaded_file.total_rows
    }
  end

  private

  def upload_params_valid?
    params[:file].present? && params[:file_type].present?
  end

  def csv_file?
    original_name = params[:file].original_filename.to_s
    original_name.downcase.end_with?('.csv')
  end

  def validate_headers(file_type)
    heading_map = CsvImportService::HEADING_MAP[file_type]
    content = params[:file].read.force_encoding('UTF-8')
    params[:file].rewind

    rows = CSV.parse(content, headers: true)
    missing = heading_map.keys - rows.headers.compact.map(&:strip)
    return nil if missing.empty?

    'Column headings do not match expected layout'
  rescue CSV::MalformedCSVError
    'Invalid CSV file: malformed content'
  end

  def dispatch_async(file_type)
    file_path = save_to_disk
    uploaded_file = UploadedFile.create!(
      file_name: params[:file].original_filename,
      file_type: file_type,
      status: :pending,
      uploaded_at: Time.current
    )

    CsvDispatchJob.perform_async(uploaded_file.id, file_path, file_type)

    redirect_to files_path, notice: 'File uploaded successfully. Processing started.'
  end

  def save_to_disk
    dir = Rails.root.join('tmp', 'uploads')
    FileUtils.mkdir_p(dir)
    path = dir.join("#{SecureRandom.uuid}.csv")
    File.binwrite(path, params[:file].read)
    params[:file].rewind
    path.relative_path_from(Rails.root).to_s
  end

  def render_error(message)
    flash.now[:alert] = message
    load_index_and_render
  end

  def missing_params_error
    flash.now[:alert] = 'Please select a file type and choose a file.'
    load_index_and_render
  end

  def load_index_and_render
    scope = UploadedFileQuery.new(params:).call
    @pagy, @uploaded_files = pagy(scope.includes(:import_errors), limit: 25)
    render :index
  end
end
