Feature: Data Tab
  As a user
  I want to view and search member data
  So that I can find and review member information including conditions and medications

  Background:
    Given the following members exist in the database:
      | Member ID | First Name | Last Name | Date of Birth | Gender | Phone        | Address 1     | Address 2 | City       | State | Zip   | Date Loaded |
      | ABC12345  | John       | Smith     | 1990-01-15    | M      | 555-123-4567 | 123 Main St   | Apt 4B    | Springfield| IL    | 62701 | 2026-01-15  |
      | DEF67890  | Jane       | Doe       | 1985-06-20    | F      | 555-987-6543 | 456 Oak Ave   |           | Chicago    | IL    | 60601 | 2026-01-15  |
      | GHI11111  | Maria      | Garcia    | 1978-03-10    | F      | 555-555-1234 | 789 Pine Blvd | Suite 100 | Miami      | FL    | 33101 | 2026-02-01  |
    And member "ABC12345" has the following conditions:
      | Diagnosis    | Code | Active |
      | Hypertension | I10  | true   |
      | Diabetes     | E11  | true   |
    And member "ABC12345" has the following medications:
      | Medication | Code          | Dosage | Route | Frequency   |
      | Lisinopril | 00071-0155-23 | 10mg   | Oral  | Once daily  |
      | Metformin  | 00378-7188-01 | 500mg  | Oral  | Twice daily |
    And I am on the Data tab

  # --- Table Display ---

  Scenario: Members table displays correct columns
    Then I should see a table with columns:
      | Column       |
      | Member ID    |
      | First Name   |
      | Last Name    |
      | Date of Birth|
      | Gender       |
      | Phone        |
      | Address      |
      | Date Loaded  |

  Scenario: Members table shows all members
    Then I should see 3 rows in the members table

  # --- Address Formatting ---

  Scenario: Address is formatted correctly with Address 2
    Then the row for member "ABC12345" should display Address as "123 Main St Apt 4B, Springfield, IL 62701"

  Scenario: Address is formatted correctly without Address 2
    Then the row for member "DEF67890" should display Address as "456 Oak Ave, Chicago, IL 60601"

  # --- Pagination ---

  Scenario: Members table is paginated
    Given 100 members exist in the database
    When I am on the Data tab
    Then I should see the first page of members
    And I should see pagination controls
    And the page should display no more than 25 rows

  Scenario: Navigate to the next page of members
    Given 100 members exist in the database
    When I am on the Data tab
    And I click the next page button
    Then I should see the second page of members

  # --- Search Filters ---

  Scenario: Filter members by Member ID
    When I enter "ABC" in the Member ID search filter
    Then I should see 1 row in the members table
    And the row should contain member "ABC12345"

  Scenario: Filter members by First Name
    When I enter "Jane" in the First Name search filter
    Then I should see 1 row in the members table
    And the row should contain member "DEF67890"

  Scenario: Filter members by Last Name
    When I enter "Garcia" in the Last Name search filter
    Then I should see 1 row in the members table
    And the row should contain member "GHI11111"

  Scenario: Filter members by Gender
    When I select "F" in the Gender search filter
    Then I should see 2 rows in the members table

  Scenario: Filter members by Date of Birth
    When I enter "1990-01-15" in the Date of Birth search filter
    Then I should see 1 row in the members table
    And the row should contain member "ABC12345"

  Scenario: Filter with no matching results
    When I enter "ZZZZZ" in the Member ID search filter
    Then I should see 0 rows in the members table
    And I should see a "No members found" message

  Scenario: Clear filters restores all members
    When I enter "John" in the First Name search filter
    And I clear all search filters
    Then I should see 3 rows in the members table

  Scenario: Combine multiple filters
    When I select "F" in the Gender search filter
    And I enter "IL" in the State search filter
    Then I should see 1 row in the members table
    And the row should contain member "DEF67890"

  # --- Member Detail Modal ---

  Scenario: Open Member Detail modal shows tabs
    When I click the Edit icon for member "ABC12345"
    Then I should see the Member Detail modal
    And the modal should display three tabs: "Member Info", "Conditions", "Medications"
    And the "Member Info" tab should be active by default

  Scenario: Member Info tab displays all member fields
    When I click the Edit icon for member "ABC12345"
    Then the "Member Info" tab should display:
      | Field        | Value          |
      | Member ID    | ABC12345       |
      | First Name   | John           |
      | Last Name    | Smith          |
      | Date of Birth| 1990-01-15     |
      | Gender       | M              |
      | Phone        | 555-123-4567   |
      | Address 1    | 123 Main St    |
      | Address 2    | Apt 4B         |
      | City         | Springfield    |
      | State        | IL             |
      | Zip          | 62701          |

  Scenario: Conditions tab displays read-only conditions table
    When I click the Edit icon for member "ABC12345"
    And I click the "Conditions" tab
    Then I should see a read-only table with 2 conditions
    And I should see a condition "Hypertension" with code "I10" and active status "true"
    And I should see a condition "Diabetes" with code "E11" and active status "true"
    And the conditions table should not be editable

  Scenario: Medications tab displays read-only medications table
    When I click the Edit icon for member "ABC12345"
    And I click the "Medications" tab
    Then I should see a read-only table with 2 medications
    And I should see a medication "Lisinopril" with code "00071-0155-23" and dosage "10mg"
    And I should see a medication "Metformin" with code "00378-7188-01" and dosage "500mg"
    And the medications table should not be editable

  Scenario: Conditions tab for member with no conditions
    When I click the Edit icon for member "DEF67890"
    And I click the "Conditions" tab
    Then I should see "No conditions found"

  Scenario: Medications tab for member with no medications
    When I click the Edit icon for member "DEF67890"
    And I click the "Medications" tab
    Then I should see "No medications found"

  Scenario: Switch between modal tabs
    When I click the Edit icon for member "ABC12345"
    And I click the "Conditions" tab
    Then the "Conditions" tab should be active
    And I click the "Member Info" tab
    Then the "Member Info" tab should be active

  Scenario: Close Member Detail modal
    When I click the Edit icon for member "ABC12345"
    And I close the modal
    Then the Member Detail modal should not be visible
    And I should see the members table

  # --- Extra Credit: Inline Editing ---

  Scenario: Edit member data from the modal
    When I click the Edit icon for member "ABC12345"
    And I change the "Phone" field to "555-000-9999"
    And I click "Save"
    Then the modal should close
    And the row for member "ABC12345" should display Phone as "555-000-9999"
    And the database should reflect the updated phone number
