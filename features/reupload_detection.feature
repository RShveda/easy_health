Feature: Re-upload Detection
  As a user
  I want to be notified when I upload a file that was previously uploaded
  So that I can decide whether to continue or start over

  # FR-RUP-01, FR-RUP-02
  Scenario: Detect previously uploaded file
    Given I have previously uploaded "members.csv" as "Members" with status "complete"
    When I visit the Files tab
    And I select "Members" as the file type
    And I upload the file "members.csv"
    Then I should see "This file was uploaded before"

  Scenario: User chooses to start over on re-upload
    Given I have previously uploaded "members.csv" as "Members" with status "complete"
    When I re-upload "members.csv" as "Members" and choose to continue
    Then the file should be processed from the beginning

  Scenario: Different file type is not flagged as re-upload
    Given I have previously uploaded "data.csv" as "Members" with status "complete"
    When I visit the Files tab
    And I select "Conditions" as the file type
    And I upload the file "data.csv"
    Then I should not see "This file was uploaded before"
