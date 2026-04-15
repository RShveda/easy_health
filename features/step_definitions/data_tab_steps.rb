Given('members have been uploaded') do
  create_list(:member, 3)
end

Given('{int} members have been uploaded') do |count|
  count.times do |i|
    create(:member, member_id: format('MBR%05d', i + 1),
                    first_name: "First#{i}", last_name: "Last#{i}")
  end
end

When('I visit the Data tab') do
  visit data_path
end

# rubocop:disable Layout/LineLength
Then('I should see a table with columns {string}, {string}, {string}, {string}, {string}, {string}, {string}, {string}') do |*columns|
  # rubocop:enable Layout/LineLength
  within('#members-table thead') do
    columns.each { |col| expect(page).to have_content(col) }
  end
end

Then('I should see {int} rows in the members table') do |count|
  within('#members-table tbody') do
    expect(page).to have_css('tr', count: count)
  end
end

# rubocop:disable Layout/LineLength
Given('a member exists with address_1 {string}, address_2 {string}, city {string}, state {string}, zip {string}') do |addr1, addr2, city, state, zip|
  # rubocop:enable Layout/LineLength
  create(:member, address_1: addr1, address_2: addr2.presence, city: city, state: state, zip: zip)
end

Then('I should see the address formatted as {string}') do |formatted|
  within('#members-table') do
    expect(page).to have_content(formatted)
  end
end

Given('a member exists with Member ID {string}') do |member_id|
  create(:member, member_id: member_id)
end

Given('a member exists with first name {string}') do |first_name|
  create(:member, first_name: first_name)
end

Given('a member exists with last name {string}') do |last_name|
  create(:member, last_name: last_name)
end

When('I search for {string} in the members table') do |term|
  within('#members-table') do
    fill_in 'search', with: term
    click_button 'Search'
  end
end
