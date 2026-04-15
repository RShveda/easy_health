Feature: File Upload
  As a user
  I want to upload CSV files for Members, Conditions, and Medications
  So that member data is persisted in the system

  Background:
    Given I am on the Files tab

  # --- File Type Selection ---

  Scenario: User sees file type selector
    Then I should see a file type selector with options "Members", "Conditions", and "Medications"
    And I should see a file upload input

  # --- Successful Uploads ---

  Scenario: Successfully upload a Members CSV
    Given I have a valid Members CSV file
    When I select "Members" as the file type
    And I upload the file
    Then I should see a success message "File uploaded successfully"
    And the members from the file should be persisted in the database
    And the file should appear in the files table

  Scenario: Successfully upload a Conditions CSV
    Given I have a valid Conditions CSV file
    And a member with ID "ABC12345" exists in the database
    When I select "Conditions" as the file type
    And I upload the file
    Then I should see a success message "File uploaded successfully"
    And the conditions from the file should be persisted in the database

  Scenario: Successfully upload a Medications CSV
    Given I have a valid Medications CSV file
    And a member with ID "ABC12345" exists in the database
    When I select "Medications" as the file type
    And I upload the file
    Then I should see a success message "File uploaded successfully"
    And the medications from the file should be persisted in the database

  # --- Format Validation Errors ---

  Scenario: Upload a non-CSV file
    When I select "Members" as the file type
    And I upload a file named "data.xlsx"
    Then I should see an error message "Improper format: file must be a CSV"

  Scenario: Upload a CSV with incorrect headings for Members
    Given I have a CSV file with headings "ID,Name,DOB"
    When I select "Members" as the file type
    And I upload the file
    Then I should see an error message containing "Incorrect headings"
    And I should see the expected headings listed

  Scenario: Upload a CSV with incorrect headings for Conditions
    Given I have a CSV file with headings "PatientID,Diagnosis,Code,Status"
    When I select "Conditions" as the file type
    And I upload the file
    Then I should see an error message containing "Incorrect headings"

  Scenario: Upload a CSV with incorrect headings for Medications
    Given I have a CSV file with headings "PatientID,Drug,Code"
    When I select "Medications" as the file type
    And I upload the file
    Then I should see an error message containing "Incorrect headings"

  # --- Missing Required Fields ---

  Scenario: Upload Members CSV with records missing required fields
    Given I have a Members CSV file where row 2 is missing "Phone"
    When I select "Members" as the file type
    And I upload the file
    Then I should see an error message containing "Records missing required fields"
    And the error should indicate which records and fields are affected

  Scenario: Upload Conditions CSV with records missing required fields
    Given I have a Conditions CSV file where row 3 is missing "Code"
    When I select "Conditions" as the file type
    And I upload the file
    Then I should see an error message containing "Records missing required fields"

  Scenario: Upload Medications CSV with records missing required fields
    Given I have a Medications CSV file where row 2 is missing "Medication"
    When I select "Medications" as the file type
    And I upload the file
    Then I should see an error message containing "Records missing required fields"

  # --- Empty File ---

  Scenario: Upload an empty CSV file
    Given I have an empty CSV file with only headers
    When I select "Members" as the file type
    And I upload the file
    Then I should see an error message "No records found in file"

  # --- Row-Level Error Reporting (Extra Credit) ---

  Scenario: Row-level error log for partially invalid file
    Given I have a Members CSV with 5 rows where rows 2 and 4 are missing required fields
    When I select "Members" as the file type
    And I upload the file
    Then the valid rows should be persisted in the database
    And I should see a row-level error log
    And the error log should show row 2 with the missing field names
    And the error log should show row 4 with the missing field names

  Scenario: File upload records the file metadata
    Given I have a valid Members CSV file named "january_members.csv"
    When I select "Members" as the file type
    And I upload the file
    Then the files table should contain a row with:
      | File Name            | Date Loaded |
      | january_members.csv  | today       |
