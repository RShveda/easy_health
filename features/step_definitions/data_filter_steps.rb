# frozen_string_literal: true

Given('a member exists with gender {string} and first name {string}') do |gender, first_name|
  create(:member, gender: gender, first_name: first_name)
end

Given('a member exists in state {string} with first name {string}') do |state, first_name|
  create(:member, state: state, first_name: first_name)
end

Given('a member born on {string} with first name {string}') do |dob, first_name|
  create(:member, date_of_birth: Date.parse(dob), first_name: first_name)
end

Given('a member with phone {string} and first name {string}') do |phone, first_name|
  create(:member, phone: phone, first_name: first_name)
end

Given('a member loaded on {string} with first name {string}') do |date, first_name|
  travel_to(Time.zone.parse(date)) { create(:member, first_name: first_name) }
end

# rubocop:disable Layout/LineLength
Given('a member exists with gender {string}, first name {string} and last name {string}') do |gender, first_name, last_name|
  create(:member, gender: gender, first_name: first_name, last_name: last_name)
end
# rubocop:enable Layout/LineLength

When('I filter by gender {string}') do |gender|
  within('#members-filter-form') do
    select gender == 'M' ? 'Male' : 'Female', from: 'filter-gender'
    click_button 'Search'
  end
end

When('I filter by state {string}') do |state|
  within('#members-filter-form') do
    fill_in 'filter-state', with: state
    click_button 'Search'
  end
end

When('I filter by date of birth from {string} to {string}') do |from, to|
  within('#members-filter-form') do
    fill_in 'filter-dob-from', with: from
    fill_in 'filter-dob-to', with: to
    click_button 'Search'
  end
end

When('I filter by phone {string}') do |phone|
  within('#members-filter-form') do
    fill_in 'filter-phone', with: phone
    click_button 'Search'
  end
end

When('I filter by date loaded from {string} to {string}') do |from, to|
  within('#members-filter-form') do
    fill_in 'filter-loaded-from', with: from
    fill_in 'filter-loaded-to', with: to
    click_button 'Search'
  end
end
