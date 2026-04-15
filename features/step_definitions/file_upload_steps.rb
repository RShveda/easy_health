When('I visit the Files tab') do
  visit files_path
end

Then('I should see a file type dropdown with options {string}, {string}, {string}') do |opt1, opt2, opt3|
  [opt1, opt2, opt3].each do |option|
    expect(page).to have_select('file_type', with_options: [option])
  end
end

Then('I should see a file upload input') do
  expect(page).to have_field('file', type: 'file')
end

Then('I should see an {string} button') do |button_text|
  expect(page).to have_button(button_text)
end

When('I select {string} as the file type') do |file_type|
  select file_type, from: 'file_type'
end

When('I upload the file {string}') do |filename|
  attach_file 'file', Rails.root.join('spec', 'fixtures', 'files', filename)
  click_button 'Upload'
end

Then('the uploaded files table should show {string} with status {string}') do |filename, status|
  within('#files-table') do
    row = find('tr', text: filename)
    expect(row).to have_content(status.capitalize)
  end
end

Then('I should see a list of rejected rows with row numbers and reasons') do
  within('#file-upload-form') do
    find('details summary').click
    expect(page).to have_css('#rejected-rows li', minimum: 1)
  end
end

Then('the rejected rows should include the non-existent Member ID') do
  within('#file-upload-form') do
    find('details summary').click
    within('#rejected-rows') do
      expect(page).to have_content('does not exist')
    end
  end
end

Given('members exist in the database') do
  %w[MBR00001 MBR00002 MBR00003].each do |mid|
    create(:member, member_id: mid, first_name: 'Test', last_name: 'User',
                    date_of_birth: Date.new(1990, 1, 1))
  end
end
