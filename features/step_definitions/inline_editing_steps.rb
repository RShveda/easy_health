# frozen_string_literal: true

When('I click the {string} button in the modal') do |button_text|
  within('#member-detail-modal') do
    click_link button_text
  end
end

Then('I should see editable fields for the member') do
  within('#member-detail-modal') do
    expect(page).to have_field('member_first_name')
    expect(page).to have_field('member_last_name')
  end
end

When('I change the first name to {string}') do |name|
  fill_in 'member_first_name', with: name
end

When('I change the last name to {string}') do |name|
  fill_in 'member_last_name', with: name
end

When('I clear the first name field') do
  fill_in 'member_first_name', with: ''
end

When('I click {string} in the modal') do |button_text|
  within('#member-detail-modal') do
    click_on button_text
  end
end

Then('I should see a validation error for {string}') do |_field|
  within('#member-detail-modal') do
    expect(page).to have_css('#edit-errors')
  end
end
