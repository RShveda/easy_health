Feature: File Upload
  As a user
  I want to upload CSV files for Members, Conditions, and Medications
  So that the data is validated and stored in the system

  # FR-UPL-01, FR-UPL-02
  Scenario: User sees file type selector and upload form
    When I visit the Files tab
    Then I should see a file type dropdown with options "Members", "Conditions", "Medications"
    And I should see a file upload input
    And I should see an "Upload" button

  # FR-UPL-07, FR-UPL-08
  Scenario: Successfully upload a valid Members CSV
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "valid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "valid_members.csv" with status "complete"

  Scenario: Successfully upload a valid Conditions CSV
    Given members exist in the database
    When I visit the Files tab
    And I select "Conditions" as the file type
    And I upload the file "valid_conditions.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "valid_conditions.csv" with status "complete"

  Scenario: Successfully upload a valid Medications CSV
    Given members exist in the database
    When I visit the Files tab
    And I select "Medications" as the file type
    And I upload the file "valid_medications.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "valid_medications.csv" with status "complete"

  # FR-UPL-03
  Scenario: Reject a non-CSV file
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "invalid_file.txt"
    Then I should see "Invalid file format. Please upload a CSV file."

  # FR-UPL-04
  Scenario: Reject a CSV with incorrect headings
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "wrong_headings.csv"
    Then I should see "Column headings do not match expected layout"

  # FR-UPL-05, FR-UPL-06
  Scenario: Partial import with some invalid rows
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "mixed_valid_invalid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "mixed_valid_invalid_members.csv" with status "partial"

  # FR-REF-01, FR-REF-02, FR-REF-03
  Scenario: Reject conditions for non-existent members
    When I visit the Files tab
    And I select "Conditions" as the file type
    And I upload the file "conditions_missing_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And the uploaded files table should show "conditions_missing_members.csv" with status "failed"
