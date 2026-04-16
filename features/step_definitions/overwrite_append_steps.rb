# frozen_string_literal: true

Then('I should see a duplicate handling selector with {string} and {string}') do |opt1, opt2|
  expect(page).to have_select('duplicate_mode', with_options: [opt1, opt2])
end

When('I select {string} as the duplicate mode') do |mode|
  select mode, from: 'duplicate_mode'
end

Then('the duplicate handling selector should default to {string}') do |default_value|
  expect(page).to have_select('duplicate_mode', selected: default_value)
end

Given('a member {string} exists with first name {string}') do |member_id, first_name|
  create(:member, member_id: member_id, first_name: first_name)
end

Then('member {string} should have first name {string}') do |member_id, expected_name|
  expect(Member.find_by(member_id: member_id).first_name).to eq(expected_name)
end

Then('there should be {int} members in the database') do |count|
  expect(Member.count).to eq(count)
end
