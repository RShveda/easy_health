Feature: Data Validation
  As a user
  I want uploaded CSV data to be validated against format rules
  So that only valid records are stored in the system

  # FR-VAL-01
  Scenario: Reject member with invalid Member ID format
    When I upload a Members CSV with Member ID "SHORT"
    Then the row should be rejected with "Member ID must be exactly 8 alphanumeric characters"

  Scenario: Accept member with valid 8-character alphanumeric Member ID
    When I upload a Members CSV with Member ID "ABC12345"
    Then the row should be imported successfully

  # FR-VAL-02
  Scenario: Reject member with invalid gender
    When I upload a Members CSV with Gender "X"
    Then the row should be rejected with "Gender must be one of: M, F, U"

  # FR-VAL-03
  Scenario: Reject member with invalid language
    When I upload a Members CSV with Language "French"
    Then the row should be rejected with "Language must be one of: English, Spanish, Other"

  Scenario: Accept member with blank language
    When I upload a Members CSV with Language ""
    Then the row should be imported successfully

  # FR-VAL-04
  Scenario: Reject member with invalid phone format
    When I upload a Members CSV with Phone "1234567890"
    Then the row should be rejected with "Phone must match format xxx-xxx-xxxx"

  # FR-VAL-05
  Scenario: Reject member with invalid state
    When I upload a Members CSV with State "ZZ"
    Then the row should be rejected with "State must be a valid 2-letter US state abbreviation"

  # FR-VAL-06
  Scenario: Reject member with invalid zip
    When I upload a Members CSV with Zip "1234"
    Then the row should be rejected with "Zip must be exactly 5 digits"

  # FR-VAL-07
  Scenario: Reject member with invalid email
    When I upload a Members CSV with Email "not-an-email"
    Then the row should be rejected with "Email must match format"

  Scenario: Accept member with blank email
    When I upload a Members CSV with Email ""
    Then the row should be imported successfully

  # FR-VAL-10
  Scenario: Reject member with invalid date of birth
    When I upload a Members CSV with Date of Birth "not-a-date"
    Then the row should be rejected with "Date of Birth must be a valid date"

  # FR-VAL-08
  Scenario: Reject condition with invalid ICD-10 code
    Given members exist in the database
    When I upload a Conditions CSV with Code "INVALID"
    Then the row should be rejected with "Code must be a valid ICD-10 format"

  # FR-VAL-09
  Scenario: Reject medication with invalid NDC code
    Given members exist in the database
    When I upload a Medications CSV with Code "INVALID"
    Then the row should be rejected with "Code must be a valid NDC format"
