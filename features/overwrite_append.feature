Feature: Overwrite vs Append Duplicate Handling
  As a user
  I want to choose whether to overwrite or append duplicate records
  So that I can control how re-uploaded data is handled

  # FR-EXT-02
  Scenario: Upload form shows duplicate handling selector
    When I visit the Files tab
    Then I should see a duplicate handling selector with "Overwrite" and "Append"

  Scenario: Overwrite mode updates existing members (default)
    Given a member "MBR00001" exists with first name "OldName"
    When I visit the Files tab
    And I select "Members" as the file type
    And I select "Overwrite" as the duplicate mode
    And I upload the file "valid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And member "MBR00001" should have first name "Jane"

  Scenario: Append mode skips deduplication and rejects duplicates
    Given a member "MBR00001" exists with first name "OldName"
    When I visit the Files tab
    And I select "Members" as the file type
    And I select "Append" as the duplicate mode
    And I upload the file "valid_members.csv"
    Then I should see "File uploaded successfully. Processing started."
    And there should be 3 members in the database
    And member "MBR00001" should have first name "OldName"

  Scenario: Overwrite is the default duplicate mode
    When I visit the Files tab
    Then the duplicate handling selector should default to "Overwrite"
