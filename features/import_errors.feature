Feature: Import Error Log
  As a user
  I want to see persistent error details for each uploaded file
  So that I can review and fix rejected rows after navigating away

  Scenario: View error log for a file with rejected rows
    Given a file "bad_members.csv" was uploaded with errors:
      | row | field    | message             |
      | 3   | phone    | must match format   |
      | 5   | gender   | must be M, F, or U  |
    When I visit the Files tab
    And I click the error details for "bad_members.csv"
    Then I should see import error "Row 3: phone — must match format"
    And I should see import error "Row 5: gender — must be M, F, or U"

  Scenario: File with no errors shows no error link
    Given a file "good_members.csv" was uploaded without errors
    When I visit the Files tab
    Then I should not see an error link for "good_members.csv"

  Scenario: Error count displayed in files table
    Given a file "mixed.csv" was uploaded with 5 errors
    When I visit the Files tab
    Then I should see "5 errors" for file "mixed.csv"

  Scenario: Errors persisted after upload with partial import
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "mixed_valid_invalid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    When I visit the Files tab
    And I click the error details for "mixed_valid_invalid_members.csv"
    Then I should see import errors for the rejected rows
