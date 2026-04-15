Feature: Data Tab Filters
  As a user
  I want to filter members by various criteria
  So that I can quickly find specific member records

  Scenario: Filter members by gender
    Given a member exists with gender "M" and first name "John"
    And a member exists with gender "F" and first name "Jane"
    When I visit the Data tab
    And I filter by gender "M"
    Then I should see "John" in the results
    And I should not see "Jane" in the results

  Scenario: Filter members by state
    Given a member exists in state "IL" with first name "Alice"
    And a member exists in state "CO" with first name "Bob"
    When I visit the Data tab
    And I filter by state "IL"
    Then I should see "Alice" in the results
    And I should not see "Bob" in the results

  Scenario: Filter members by date of birth range
    Given a member born on "1980-01-15" with first name "Older"
    And a member born on "2000-06-20" with first name "Younger"
    When I visit the Data tab
    And I filter by date of birth from "1975-01-01" to "1990-12-31"
    Then I should see "Older" in the results
    And I should not see "Younger" in the results

  Scenario: Filter members by phone
    Given a member with phone "555-111-2222" and first name "PhoneMatch"
    And a member with phone "555-999-8888" and first name "PhoneOther"
    When I visit the Data tab
    And I filter by phone "111"
    Then I should see "PhoneMatch" in the results
    And I should not see "PhoneOther" in the results

  Scenario: Filter members by date loaded range
    Given a member loaded on "2026-01-15" with first name "OldLoad"
    And a member loaded on "2026-04-10" with first name "NewLoad"
    When I visit the Data tab
    And I filter by date loaded from "2026-04-01" to "2026-04-30"
    Then I should see "NewLoad" in the results
    And I should not see "OldLoad" in the results

  Scenario: Combine text search with gender filter
    Given a member exists with gender "M", first name "John" and last name "Smith"
    And a member exists with gender "M", first name "Bob" and last name "Jones"
    And a member exists with gender "F", first name "Jane" and last name "Smith"
    When I visit the Data tab
    And I search for "Smith" in the members table
    And I filter by gender "M"
    Then I should see "John" in the results
    And I should not see "Bob" in the results
    And I should not see "Jane" in the results
