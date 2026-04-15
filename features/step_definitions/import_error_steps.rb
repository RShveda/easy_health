# frozen_string_literal: true

Given('a file {string} was uploaded with errors:') do |file_name, table|
  uploaded_file = create(:uploaded_file, :partial, file_name: file_name)
  table.hashes.each do |row|
    create(:import_error, uploaded_file: uploaded_file,
                          row_number: row['row'].to_i,
                          field_name: row['field'],
                          error_message: row['message'])
  end
end

Given('a file {string} was uploaded without errors') do |file_name|
  create(:uploaded_file, :complete, file_name: file_name)
end

Given('a file {string} was uploaded with {int} errors') do |file_name, count|
  uploaded_file = create(:uploaded_file, :partial, file_name: file_name)
  count.times do |i|
    create(:import_error, uploaded_file: uploaded_file, row_number: i + 2,
                          field_name: 'phone', error_message: 'must match format')
  end
end

When('I click the error details for {string}') do |file_name|
  row = find('#files-table tbody tr', text: file_name)
  within(row) do
    find('details summary').click
  end
end

Then('I should see import error {string}') do |error_text|
  expect(page).to have_content(error_text)
end

Then('I should not see an error link for {string}') do |file_name|
  row = find('#files-table tbody tr', text: file_name)
  within(row) do
    expect(page).to have_no_css('details')
  end
end

Then('I should see {string} for file {string}') do |text, file_name|
  row = find('#files-table tbody tr', text: file_name)
  within(row) do
    expect(page).to have_content(text)
  end
end

Then('I should see import errors for the rejected rows') do
  expect(page).to have_css('.import-error-list li', minimum: 1)
end
