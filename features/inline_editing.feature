Feature: Inline Member Editing
  As a user
  I want to edit member data from the detail modal
  So that I can correct or update member information

  # FR-EXT-01
  Scenario: Edit member fields in the detail modal
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    And I click the "Edit" button in the modal
    Then I should see editable fields for the member

  Scenario: Save edited member data
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    And I click the "Edit" button in the modal
    And I change the first name to "Jonathan"
    And I click "Save" in the modal
    Then I should see "Jonathan" in the member info
    And I should see "Member updated successfully"

  Scenario: Validation error on save
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    And I click the "Edit" button in the modal
    And I clear the first name field
    And I click "Save" in the modal
    Then I should see a validation error for "first_name"

  Scenario: Cancel editing returns to read-only view
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    And I click the "Edit" button in the modal
    And I change the first name to "Changed"
    And I click "Cancel" in the modal
    Then I should see "John" in the member info

  Scenario: Updated member data reflects in the members table
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    And I click the "Edit" button in the modal
    And I change the last name to "Smith"
    And I click "Save" in the modal
    When I visit the Data tab
    Then I should see "Smith" in the results
