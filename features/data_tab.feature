Feature: Data Tab
  As a user
  I want to view, search, and inspect member data
  So that I can review uploaded healthcare records

  # FR-DAT-01, FR-DAT-02
  Scenario: Display members table
    Given members have been uploaded
    When I visit the Data tab
    Then I should see a table with columns "Member ID", "First Name", "Last Name", "Date of Birth", "Gender", "Phone", "Address", "Date Loaded"

  # FR-DAT-03
  Scenario: Address column is properly formatted
    Given a member exists with address_1 "123 Main St", address_2 "Apt 4B", city "Springfield", state "IL", zip "62704"
    When I visit the Data tab
    Then I should see the address formatted as "123 Main St Apt 4B, Springfield, IL 62704"

  Scenario: Address without address_2 is properly formatted
    Given a member exists with address_1 "456 Oak Ave", address_2 "", city "Denver", state "CO", zip "80202"
    When I visit the Data tab
    Then I should see the address formatted as "456 Oak Ave, Denver, CO 80202"

  # FR-DAT-01
  Scenario: Paginated members table
    Given 30 members have been uploaded
    When I visit the Data tab
    Then I should see 25 rows in the members table
    And I should see pagination controls

  # FR-DAT-04
  Scenario: Search members by Member ID
    Given a member exists with Member ID "ABC12345"
    And a member exists with Member ID "XYZ99999"
    When I visit the Data tab
    And I search for "ABC12345" in the members table
    Then I should see "ABC12345" in the results
    And I should not see "XYZ99999" in the results

  Scenario: Search members by first name
    Given a member exists with first name "Alice"
    And a member exists with first name "Bob"
    When I visit the Data tab
    And I search for "Alice" in the members table
    Then I should see "Alice" in the results
    And I should not see "Bob" in the results

  Scenario: Search members by last name
    Given a member exists with last name "Garcia"
    And a member exists with last name "Williams"
    When I visit the Data tab
    And I search for "Garcia" in the members table
    Then I should see "Garcia" in the results
    And I should not see "Williams" in the results
