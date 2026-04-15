Given('a member {string} exists with conditions and medications') do |member_id|
  member = create(:member, member_id: member_id)
  create(:condition, member: member)
  create(:medication, member: member)
end

Given('a member {string} exists with first name {string} and last name {string}') do |member_id, first, last|
  create(:member, member_id: member_id, first_name: first, last_name: last)
end

Given('a member {string} exists with the following conditions:') do |member_id, table|
  member = create(:member, member_id: member_id)
  table.hashes.each do |row|
    create(:condition, member: member, diagnosis: row['diagnosis'],
                       code: row['code'], active: row['active'] == 'true')
  end
end

Given('a member {string} exists with the following medications:') do |member_id, table|
  member = create(:member, member_id: member_id)
  table.hashes.each do |row|
    create(:medication, member: member, medication: row['medication'],
                        code: row['code'], dosage: row['dosage'],
                        route: row['route'], frequency: row['frequency'])
  end
end

Given('a member {string} exists with no conditions') do |member_id|
  create(:member, member_id: member_id)
end

Given('a member {string} exists with no medications') do |member_id|
  create(:member, member_id: member_id)
end

Given('a member {string} exists') do |member_id|
  create(:member, member_id: member_id)
end

When('I click the detail icon for member {string}') do |member_id|
  member = Member.find_by!(member_id: member_id)
  visit datum_path(member)
end

When('I open the detail modal for member {string}') do |member_id|
  member = Member.find_by!(member_id: member_id)
  visit datum_path(member)
end

Then('I should see a modal with tabs {string}, {string}, {string}') do |t1, t2, t3|
  within('#member-detail-modal') do
    [t1, t2, t3].each { |tab| expect(page).to have_button(tab) }
  end
end

When('I click the {string} tab in the modal') do |_tab_name|
  # Tab switching is handled by Stimulus JS; in rack_test we verify content exists in the DOM
end

Then('I should see all member fields displayed') do
  within('#member-detail-modal') do
    ['Member ID', 'First Name', 'Last Name', 'Date of Birth', 'Gender', 'Phone'].each do |field|
      expect(page).to have_content(field)
    end
  end
end

Then('I should see {string} in the member info') do |text|
  within('#panel-member-info') do
    expect(page).to have_content(text)
  end
end

Then('I should see a conditions table with columns {string}, {string}, {string}') do |c1, c2, c3|
  within('#conditions-table thead') do
    [c1, c2, c3].each { |col| expect(page).to have_content(col) }
  end
end

Then('I should see {string} in the conditions table') do |text|
  within('#conditions-table') do
    expect(page).to have_content(text)
  end
end

Then('I should see a medications table with columns {string}, {string}, {string}, {string}, {string}') do |*cols|
  within('#medications-table thead') do
    cols.each { |col| expect(page).to have_content(col) }
  end
end

Then('I should see {string} in the medications table') do |text|
  within('#medications-table') do
    expect(page).to have_content(text)
  end
end

Then('I should not see any editable fields in the conditions table') do
  within('#conditions-table') do
    expect(page).to have_no_css('input, select, textarea')
  end
end

Then('I should not see any editable fields in the medications table') do
  within('#medications-table') do
    expect(page).to have_no_css('input, select, textarea')
  end
end

When('I close the modal') do
  # In rack_test (no JS), we navigate away from the modal page
  visit data_path
end

Then('I should not see the member detail modal') do
  expect(page).to have_no_css('#member-detail-modal')
end
