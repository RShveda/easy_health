# frozen_string_literal: true

Given('a file {string} has been fully processed with {int} imported and {int} rejected') \
  do |file_name, imported, rejected|
  total = imported + rejected
  uploaded_file = create(:uploaded_file, :complete, file_name: file_name, total_rows: total)
  rejected.times do |i|
    create(:import_error, uploaded_file: uploaded_file, row_number: i + 2,
                          field_name: 'phone', error_message: 'must match format')
  end
end

Given('a file {string} has been processed with {int} imported and {int} rejected') do |file_name, imported, rejected|
  total = imported + rejected
  uploaded_file = create(:uploaded_file, :partial, file_name: file_name, total_rows: total)
  rejected.times do |i|
    create(:import_error, uploaded_file: uploaded_file, row_number: i + 2,
                          field_name: 'phone', error_message: 'must match format')
  end
end
