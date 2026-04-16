Feature: Upload Progress Tracking
  As a user
  I want to see processing progress after uploading a CSV
  So that I know how the background processing is going

  Scenario: File shows processing status after upload
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "valid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "valid_members.csv"

  Scenario: Completed file shows final status with row counts
    Given a file "members.csv" has been fully processed with 3 imported and 0 rejected
    When I visit the Files tab
    Then the uploaded files table should show "members.csv" with status "complete"

  Scenario: Partial file shows error count
    Given a file "bad.csv" has been processed with 2 imported and 3 rejected
    When I visit the Files tab
    Then the uploaded files table should show "bad.csv" with status "partial"
    And I should see "3 errors" for file "bad.csv"
