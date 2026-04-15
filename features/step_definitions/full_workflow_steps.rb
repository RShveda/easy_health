# frozen_string_literal: true

Then('the uploaded files table should show {int} files') do |count|
  within('#files-table tbody') do
    expect(page).to have_css('tr', count: count)
  end
end

Then('all files should have status {string}') do |status|
  within('#files-table tbody') do
    all('tr').each do |row|
      expect(row).to have_content(status.capitalize)
    end
  end
end

Then('I should see {int} members in the members table') do |count|
  within('#members-table tbody') do
    expect(page).to have_css('tr', count: count)
  end
end

When('I click the detail icon for the first member') do
  member = Member.order(:created_at).first
  visit datum_path(member)
end

Then('I should see the member detail modal') do
  expect(page).to have_css('#member-detail-modal')
end

Then('I should see conditions for this member') do
  within('#panel-conditions') do
    expect(page).to have_css('#conditions-table tbody tr', minimum: 1)
  end
end

Then('I should see medications for this member') do
  within('#panel-medications') do
    expect(page).to have_css('#medications-table tbody tr', minimum: 1)
  end
end
