Feature: Full Workflow Integration
  As a user
  I want to upload all three file types and view the resulting data
  So that the complete system works end to end

  Scenario: Complete upload and view workflow
    # Upload members first
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "valid_members.csv"
    Then I should see "File uploaded successfully. Processing started."

    # Upload conditions (references existing members)
    When I select "Conditions" as the file type
    And I upload the file "valid_conditions.csv"
    Then I should see "File uploaded successfully. Processing started."

    # Upload medications (references existing members)
    When I select "Medications" as the file type
    And I upload the file "valid_medications.csv"
    Then I should see "File uploaded successfully. Processing started."

    # Verify Files tab shows all uploads
    Then the uploaded files table should show 3 files
    And all files should have status "complete"

    # Switch to Data tab and verify
    When I click the "Data" tab
    Then I should see 3 members in the members table

    # Open member detail and check conditions/medications
    When I click the detail icon for the first member
    Then I should see the member detail modal
    When I click the "Conditions" tab in the modal
    Then I should see conditions for this member
    When I click the "Medications" tab in the modal
    Then I should see medications for this member
