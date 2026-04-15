Then('I should see a {string} tab') do |tab_name|
  expect(page).to have_link(tab_name, class: 'tab-link')
end

Then('the {string} tab should be active') do |tab_name|
  expect(page).to have_link(tab_name, class: 'tab-link') do |link|
    link['aria-current'] == 'page'
  end
end

Given('I am on the Files tab') do
  visit files_path
end

Given('I am on the Data tab') do
  visit data_path
end

When('I click the {string} tab') do |tab_name|
  click_link tab_name
end

Then('I should see the members table') do
  expect(page).to have_css('#members-table')
end

Then('I should see the file upload form') do
  expect(page).to have_css('#file-upload-form')
end
