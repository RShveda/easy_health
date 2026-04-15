Feature: Data Validation
  As a user
  I want uploaded data to be validated against format rules
  So that only clean, correctly formatted data is persisted

  Background:
    Given I am on the Files tab

  # --- Member ID Validation ---

  Scenario: Valid 8-digit alphanumeric Member ID is accepted
    Given I have a Members CSV with Member ID "ABC12345"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Member ID shorter than 8 characters is rejected
    Given I have a Members CSV with Member ID "ABC123"
    When I upload the file as "Members"
    Then I should see a validation error for "Member ID" indicating "must be 8 alphanumeric characters"

  Scenario: Member ID longer than 8 characters is rejected
    Given I have a Members CSV with Member ID "ABC1234567"
    When I upload the file as "Members"
    Then I should see a validation error for "Member ID" indicating "must be 8 alphanumeric characters"

  Scenario: Member ID with special characters is rejected
    Given I have a Members CSV with Member ID "ABC-1234"
    When I upload the file as "Members"
    Then I should see a validation error for "Member ID" indicating "must be 8 alphanumeric characters"

  # --- Gender Validation ---

  Scenario Outline: Valid gender values are accepted
    Given I have a Members CSV with Gender "<gender>"
    When I upload the file as "Members"
    Then the record should be persisted successfully

    Examples:
      | gender |
      | M      |
      | F      |
      | U      |

  Scenario: Invalid gender value is rejected
    Given I have a Members CSV with Gender "X"
    When I upload the file as "Members"
    Then I should see a validation error for "Gender" indicating "must be M, F, or U"

  # --- Language Validation ---

  Scenario Outline: Valid language values are accepted
    Given I have a Members CSV with Language "<language>"
    When I upload the file as "Members"
    Then the record should be persisted successfully

    Examples:
      | language |
      | English  |
      | Spanish  |
      | Other    |

  Scenario: Invalid language value is rejected
    Given I have a Members CSV with Language "French"
    When I upload the file as "Members"
    Then I should see a validation error for "Language" indicating "must be English, Spanish, or Other"

  Scenario: Blank language is accepted (optional field)
    Given I have a Members CSV with Language ""
    When I upload the file as "Members"
    Then the record should be persisted successfully

  # --- Phone Validation ---

  Scenario: Valid phone number is accepted
    Given I have a Members CSV with Phone "555-123-4567"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Phone number without dashes is rejected
    Given I have a Members CSV with Phone "5551234567"
    When I upload the file as "Members"
    Then I should see a validation error for "Phone" indicating "must match format xxx-xxx-xxxx"

  Scenario: Phone number with wrong format is rejected
    Given I have a Members CSV with Phone "(555) 123-4567"
    When I upload the file as "Members"
    Then I should see a validation error for "Phone" indicating "must match format xxx-xxx-xxxx"

  # --- State Validation ---

  Scenario: Valid 2-letter state abbreviation is accepted
    Given I have a Members CSV with State "IL"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Invalid state abbreviation is rejected
    Given I have a Members CSV with State "Illinois"
    When I upload the file as "Members"
    Then I should see a validation error for "State" indicating "must be a 2-letter abbreviation"

  # --- Zip Code Validation ---

  Scenario: Valid 5-digit zip code is accepted
    Given I have a Members CSV with Zip "62701"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Zip code with wrong length is rejected
    Given I have a Members CSV with Zip "6270"
    When I upload the file as "Members"
    Then I should see a validation error for "Zip" indicating "must be 5 digits"

  Scenario: Zip code with letters is rejected
    Given I have a Members CSV with Zip "6270A"
    When I upload the file as "Members"
    Then I should see a validation error for "Zip" indicating "must be 5 digits"

  Scenario: Extended zip code (zip+4) is rejected
    Given I have a Members CSV with Zip "62701-1234"
    When I upload the file as "Members"
    Then I should see a validation error for "Zip" indicating "must be 5 digits"

  # --- Email Validation ---

  Scenario: Valid email is accepted
    Given I have a Members CSV with Email "john@example.com"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Invalid email format is rejected
    Given I have a Members CSV with Email "not-an-email"
    When I upload the file as "Members"
    Then I should see a validation error for "Email" indicating "must be a valid email address"

  Scenario: Blank email is accepted (optional field)
    Given I have a Members CSV with Email ""
    When I upload the file as "Members"
    Then the record should be persisted successfully

  # --- Date of Birth Validation ---

  Scenario: Valid date of birth is accepted
    Given I have a Members CSV with Date of Birth "1990-01-15"
    When I upload the file as "Members"
    Then the record should be persisted successfully

  Scenario: Invalid date of birth is rejected
    Given I have a Members CSV with Date of Birth "not-a-date"
    When I upload the file as "Members"
    Then I should see a validation error for "Date of Birth" indicating "must be a valid date"

  Scenario: Future date of birth is rejected
    Given I have a Members CSV with Date of Birth "2099-01-01"
    When I upload the file as "Members"
    Then I should see a validation error for "Date of Birth" indicating "must not be in the future"

  # --- ICD-10 Code Validation (Conditions) ---

  Scenario: Valid ICD-10 code is accepted
    Given a member with ID "ABC12345" exists
    And I have a Conditions CSV with Code "I10"
    When I upload the file as "Conditions"
    Then the record should be persisted successfully

  Scenario: Valid ICD-10 code with subcategory is accepted
    Given a member with ID "ABC12345" exists
    And I have a Conditions CSV with Code "E11.65"
    When I upload the file as "Conditions"
    Then the record should be persisted successfully

  Scenario: Invalid ICD-10 code format is rejected
    Given a member with ID "ABC12345" exists
    And I have a Conditions CSV with Code "INVALID"
    When I upload the file as "Conditions"
    Then I should see a validation error for "Code" indicating "must be a valid ICD-10 code"

  # --- NDC Code Validation (Medications) ---

  Scenario: Valid NDC code is accepted
    Given a member with ID "ABC12345" exists
    And I have a Medications CSV with Code "00071-0155-23"
    When I upload the file as "Medications"
    Then the record should be persisted successfully

  Scenario: Invalid NDC code format is rejected
    Given a member with ID "ABC12345" exists
    And I have a Medications CSV with Code "INVALID"
    When I upload the file as "Medications"
    Then I should see a validation error for "Code" indicating "must be a valid NDC code"

  # --- Active Field Validation (Conditions) ---

  Scenario: Active field with valid boolean is accepted
    Given a member with ID "ABC12345" exists
    And I have a Conditions CSV with Active "true"
    When I upload the file as "Conditions"
    Then the record should be persisted successfully

  Scenario: Blank Active field defaults to false
    Given a member with ID "ABC12345" exists
    And I have a Conditions CSV with Active ""
    When I upload the file as "Conditions"
    Then the record should be persisted with Active as "false"

  # --- Required vs Optional Fields ---

  Scenario: Record with all required fields and no optional fields is accepted
    Given I have a Members CSV with only required fields filled in
    When I upload the file as "Members"
    Then the record should be persisted successfully
    And Language should be nil
    And Address 2 should be nil
    And Email should be nil

  Scenario: Record missing a required field is rejected
    Given I have a Members CSV where "First Name" is blank
    When I upload the file as "Members"
    Then I should see a validation error for "First Name" indicating "is required"

  # --- Conditions Member ID Reference ---

  Scenario: Condition referencing non-existent Member ID is rejected
    Given no member with ID "ZZZ99999" exists
    And I have a Conditions CSV with Member ID "ZZZ99999"
    When I upload the file as "Conditions"
    Then I should see a validation error indicating "Member ID ZZZ99999 does not exist"

  # --- Medications Member ID Reference ---

  Scenario: Medication referencing non-existent Member ID is rejected
    Given no member with ID "ZZZ99999" exists
    And I have a Medications CSV with Member ID "ZZZ99999"
    When I upload the file as "Medications"
    Then I should see a validation error indicating "Member ID ZZZ99999 does not exist"
