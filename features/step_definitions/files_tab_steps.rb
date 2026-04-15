Given('the following files have been uploaded:') do |table|
  table.hashes.each do |row|
    create(:uploaded_file,
           file_name: row['file_name'],
           file_type: row['file_type'].downcase,
           status: row['status'],
           uploaded_at: row['uploaded_at'] ? Time.zone.parse(row['uploaded_at']) : Time.current)
  end
end

Given('{int} files have been uploaded') do |count|
  count.times do |i|
    create(:uploaded_file, :complete,
           file_name: "file_#{i + 1}.csv",
           uploaded_at: (count - i).minutes.ago)
  end
end

Given('multiple files have been uploaded') do
  create(:uploaded_file, :complete, file_name: 'alpha.csv', uploaded_at: 2.days.ago)
  create(:uploaded_file, :complete, file_name: 'beta.csv', uploaded_at: 1.day.ago)
  create(:uploaded_file, :partial, file_name: 'gamma.csv', uploaded_at: 1.hour.ago)
end

Then('I should see a table with columns {string}, {string}, {string}, {string}') do |c1, c2, c3, c4|
  within('#files-table thead') do
    [c1, c2, c3, c4].each { |col| expect(page).to have_content(col) }
  end
end

Then('I should see {int} rows in the uploaded files table') do |count|
  within('#files-table tbody') do
    expect(page).to have_css('tr', count: count)
  end
end

Then('I should see pagination controls') do
  expect(page).to have_css('#pagination')
  expect(page).to have_css('.pagy-nav, .pagy nav, nav.pagy', minimum: 1)
end

When('I sort by {string} ascending') do |column_name|
  within('#files-table thead') do
    click_link column_name
  end
  # If currently desc, first click goes to asc
end

When('I sort by {string} descending') do |column_name|
  within('#files-table thead') do
    click_link column_name
    # Click once for asc, click again for desc
    click_link column_name
  end
end

Then('the files should be sorted alphabetically by name') do
  within('#files-table tbody') do
    names = all('tr td:first-child').map(&:text)
    expect(names).to eq(names.sort)
  end
end

Then('the most recently uploaded file should appear first') do
  within('#files-table tbody') do
    first_name = find('tr:first-child td:first-child').text
    expect(first_name).to eq('gamma.csv')
  end
end

When('I search for {string} in the files table') do |term|
  within('#files-table') do
    fill_in 'search', with: term
    click_button 'Search'
  end
end

Then('I should see {string} in the results') do |text|
  table_id = page.has_css?('#files-table') ? '#files-table' : '#members-table'
  within(table_id) do
    expect(page).to have_content(text)
  end
end

Then('I should not see {string} in the results') do |text|
  table_id = page.has_css?('#files-table') ? '#files-table' : '#members-table'
  within("#{table_id} tbody") do
    expect(page).to have_no_content(text)
  end
end
