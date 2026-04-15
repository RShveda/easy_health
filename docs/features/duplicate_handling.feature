Feature: Duplicate Handling
  As a user
  I want duplicate records to be handled automatically
  So that I always have the most current member data without duplicates

  # --- Member ID Duplicates ---

  Scenario: Duplicate member detected by Member ID is overwritten
    Given a member exists with the following data:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | ABC12345  | John       | Smith     | 1990-01-15    | M      | 555-123-4567 |
    And I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | ABC12345  | Jonathan   | Smith     | 1990-01-15    | M      | 555-999-0000 |
    When I select "Members" as the file type
    And I upload the file
    Then the member with ID "ABC12345" should have First Name "Jonathan"
    And the member with ID "ABC12345" should have Phone "555-999-0000"
    And there should be exactly 1 member with ID "ABC12345"

  # --- Name + DOB + Gender Duplicates ---

  Scenario: Duplicate member detected by First Name + Last Name + DOB + Gender is overwritten
    Given a member exists with the following data:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | AAA11111  | Jane       | Doe       | 1985-06-20    | F      | 555-111-2222 |
    And I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | BBB22222  | Jane       | Doe       | 1985-06-20    | F      | 555-333-4444 |
    When I select "Members" as the file type
    And I upload the file
    Then there should be exactly 1 member with First Name "Jane" and Last Name "Doe"
    And that member should have Member ID "BBB22222"
    And that member should have Phone "555-333-4444"

  Scenario: Members with same name but different DOB are not considered duplicates
    Given a member exists with the following data:
      | Member ID | First Name | Last Name | Date of Birth | Gender |
      | AAA11111  | Jane       | Doe       | 1985-06-20    | F      |
    And I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender |
      | BBB22222  | Jane       | Doe       | 1990-03-10    | F      |
    When I select "Members" as the file type
    And I upload the file
    Then there should be 2 members with First Name "Jane" and Last Name "Doe"

  Scenario: Members with same name and DOB but different Gender are not considered duplicates
    Given a member exists with the following data:
      | Member ID | First Name | Last Name | Date of Birth | Gender |
      | AAA11111  | Alex       | Johnson   | 1992-11-05    | M      |
    And I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender |
      | BBB22222  | Alex       | Johnson   | 1992-11-05    | F      |
    When I select "Members" as the file type
    And I upload the file
    Then there should be 2 members with First Name "Alex" and Last Name "Johnson"

  # --- Conditions Duplicates ---

  Scenario: Uploading conditions for an existing member replaces previous conditions
    Given a member with ID "ABC12345" exists with a condition:
      | Diagnosis   | Code    | Active |
      | Hypertension| I10     | true   |
    And I am on the Files tab
    And I have a Conditions CSV containing:
      | Member ID | Diagnosis | Code | Active |
      | ABC12345  | Diabetes  | E11  | true   |
    When I select "Conditions" as the file type
    And I upload the file
    Then member "ABC12345" should have 1 condition
    And the condition should be "Diabetes" with code "E11"

  # --- Medications Duplicates ---

  Scenario: Uploading medications for an existing member replaces previous medications
    Given a member with ID "ABC12345" exists with a medication:
      | Medication  | Code           | Dosage |
      | Lisinopril  | 00071-0155-23  | 10mg   |
    And I am on the Files tab
    And I have a Medications CSV containing:
      | Member ID | Medication | Code          | Dosage | Route | Frequency |
      | ABC12345  | Metformin  | 00378-7188-01 | 500mg  | Oral  | Twice daily |
    When I select "Medications" as the file type
    And I upload the file
    Then member "ABC12345" should have 1 medication
    And the medication should be "Metformin" with code "00378-7188-01"

  # --- Multiple Duplicates in Single File ---

  Scenario: File containing duplicate Member IDs uses the last occurrence
    Given I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | ABC12345  | John       | Smith     | 1990-01-15    | M      | 555-111-1111 |
      | ABC12345  | John       | Smith     | 1990-01-15    | M      | 555-222-2222 |
    When I select "Members" as the file type
    And I upload the file
    Then there should be exactly 1 member with ID "ABC12345"
    And that member should have Phone "555-222-2222"

  # --- Extra Credit: Overwrite vs Append ---

  Scenario: User selects append mode for duplicate records
    Given a member exists with the following data:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | ABC12345  | John       | Smith     | 1990-01-15    | M      | 555-123-4567 |
    And I am on the Files tab
    And I have a Members CSV containing:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        |
      | ABC12345  | Jonathan   | Smith     | 1990-01-15    | M      | 555-999-0000 |
    When I select "Members" as the file type
    And I select "Append" as the duplicate handling mode
    And I upload the file
    Then there should be 2 member records with ID "ABC12345"
