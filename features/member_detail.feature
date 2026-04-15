Feature: Member Detail Modal
  As a user
  I want to view detailed member information including conditions and medications
  So that I can review a member's complete healthcare record

  # FR-DAT-05, FR-DAT-06, FR-DAT-07
  Scenario: Open member detail modal
    Given a member "ABC12345" exists with conditions and medications
    When I visit the Data tab
    And I click the detail icon for member "ABC12345"
    Then I should see a modal with tabs "Member Info", "Conditions", "Medications"

  Scenario: View member info tab
    Given a member "ABC12345" exists with first name "John" and last name "Doe"
    When I open the detail modal for member "ABC12345"
    Then I should see all member fields displayed
    And I should see "John" in the member info
    And I should see "Doe" in the member info

  # FR-DAT-08
  Scenario: View conditions tab
    Given a member "ABC12345" exists with the following conditions:
      | diagnosis    | code    | active |
      | Hypertension | I10     | true   |
      | Diabetes     | E11.9   | false  |
    When I open the detail modal for member "ABC12345"
    And I click the "Conditions" tab in the modal
    Then I should see a conditions table with columns "Diagnosis", "Code", "Active"
    And I should see "Hypertension" in the conditions table
    And I should see "Diabetes" in the conditions table

  # FR-DAT-09
  Scenario: View medications tab
    Given a member "ABC12345" exists with the following medications:
      | medication  | code           | dosage | route | frequency    |
      | Lisinopril  | 0591-0405-01   | 10mg   | Oral  | Once daily   |
    When I open the detail modal for member "ABC12345"
    And I click the "Medications" tab in the modal
    Then I should see a medications table with columns "Medication", "Code", "Dosage", "Route", "Frequency"
    And I should see "Lisinopril" in the medications table

  Scenario: Member with no conditions
    Given a member "ABC12345" exists with no conditions
    When I open the detail modal for member "ABC12345"
    And I click the "Conditions" tab in the modal
    Then I should see "No conditions found"

  Scenario: Member with no medications
    Given a member "ABC12345" exists with no medications
    When I open the detail modal for member "ABC12345"
    And I click the "Medications" tab in the modal
    Then I should see "No medications found"

  # FR-DAT-10
  Scenario: Conditions and medications are read-only
    Given a member "ABC12345" exists with conditions and medications
    When I open the detail modal for member "ABC12345"
    And I click the "Conditions" tab in the modal
    Then I should not see any editable fields in the conditions table
    When I click the "Medications" tab in the modal
    Then I should not see any editable fields in the medications table

  Scenario: Close member detail modal
    Given a member "ABC12345" exists
    When I open the detail modal for member "ABC12345"
    And I close the modal
    Then I should not see the member detail modal
