class FilesController < ApplicationController
  include Pagy::Backend

  def index
    @active_tab = 'files'
    scope = UploadedFileQuery.new(params:).call
    @pagy, @uploaded_files = pagy(scope.includes(:import_errors), limit: 25)
  end

  def create
    @active_tab = 'files'
    return missing_params_error unless upload_params_valid?

    result = import_csv
    apply_flash(result)
    @row_errors = result.row_errors if result.row_errors.any?
    load_index_and_render
  end

  private

  def upload_params_valid?
    params[:file].present? && params[:file_type].present?
  end

  def import_csv
    CsvImportService.new(params[:file], params[:file_type].downcase).call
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

  def apply_flash(result)
    if result.file_error
      flash.now[:alert] = friendly_file_error(result.file_error)
    elsif result.rows_rejected.zero?
      flash.now[:notice] = "Imported #{result.rows_imported} of #{result.rows_imported} rows"
    else
      apply_row_error_flash(result)
    end
  end

  def apply_row_error_flash(result)
    total = result.rows_imported + result.rows_rejected
    if result.rows_imported.zero?
      flash.now[:alert] = "0 of #{total} rows imported. #{total} rows rejected."
    else
      flash.now[:warning] = "Imported #{result.rows_imported} of #{total} rows. #{result.rows_rejected} rows rejected."
    end
  end

  def friendly_file_error(message)
    if message.include?('must be a CSV')
      'Invalid file format. Please upload a CSV file.'
    elsif message.include?('Missing required headers')
      'Column headings do not match expected layout'
    else
      message
    end
  end
end
