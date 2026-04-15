Feature: Duplicate Handling
  As a user
  I want duplicate records to be detected and overwritten
  So that the database stays consistent without manual cleanup

  # FR-DUP-01
  Scenario: Overwrite existing member by Member ID
    Given a member exists with Member ID "ABC12345" and last name "Smith"
    When I upload a Members CSV with Member ID "ABC12345" and last name "Johnson"
    Then the member with ID "ABC12345" should have last name "Johnson"
    And there should be exactly 1 member with ID "ABC12345"

  # FR-DUP-02
  Scenario: Overwrite existing member by name, DOB, and gender match
    Given a member exists with first name "Jane", last name "Doe", DOB "1990-01-15", and gender "F"
    When I upload a Members CSV with a different Member ID but same first name "Jane", last name "Doe", DOB "1990-01-15", and gender "F"
    Then there should be exactly 1 member with first name "Jane" and last name "Doe"
    And the member's data should reflect the latest upload

  # FR-DUP-03
  Scenario: Conditions are replaced when member is re-imported
    Given a member "ABC12345" exists with 2 conditions
    When I upload a Conditions CSV with 3 conditions for member "ABC12345"
    Then member "ABC12345" should have exactly 3 conditions

  Scenario: Medications are replaced when member is re-imported
    Given a member "ABC12345" exists with 2 medications
    When I upload a Medications CSV with 1 medication for member "ABC12345"
    Then member "ABC12345" should have exactly 1 medication
