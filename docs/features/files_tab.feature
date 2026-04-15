Feature: Files Tab
  As a user
  I want to see a list of previously uploaded files
  So that I can track what data has been loaded into the system

  Background:
    Given the following files have been uploaded:
      | File Name              | Date Loaded |
      | members_jan.csv        | 2026-01-15  |
      | conditions_jan.csv     | 2026-01-16  |
      | medications_jan.csv    | 2026-01-17  |
      | members_feb.csv        | 2026-02-01  |
      | conditions_feb.csv     | 2026-02-02  |
    And I am on the Files tab

  # --- Table Display ---

  Scenario: Files table displays correct columns
    Then I should see a table with columns "File Name" and "Date Loaded"

  Scenario: Files table shows all uploaded files
    Then I should see 5 rows in the files table

  Scenario: Files are displayed with correct data
    Then the files table should contain a row with:
      | File Name           | Date Loaded |
      | members_jan.csv     | 2026-01-15  |

  # --- Pagination ---

  Scenario: Files table is paginated
    Given 50 files have been uploaded
    When I am on the Files tab
    Then I should see the first page of files
    And I should see pagination controls
    And the page should display no more than 25 rows

  Scenario: Navigate to the next page of files
    Given 50 files have been uploaded
    When I am on the Files tab
    And I click the next page button
    Then I should see the second page of files

  # --- Sorting ---

  Scenario: Sort files by File Name ascending
    When I click the "File Name" column header
    Then the files should be sorted by File Name in ascending order

  Scenario: Sort files by File Name descending
    When I click the "File Name" column header twice
    Then the files should be sorted by File Name in descending order

  Scenario: Sort files by Date Loaded ascending
    When I click the "Date Loaded" column header
    Then the files should be sorted by Date Loaded in ascending order

  Scenario: Sort files by Date Loaded descending
    When I click the "Date Loaded" column header twice
    Then the files should be sorted by Date Loaded in descending order

  # --- Searching ---

  Scenario: Search files by File Name
    When I enter "members" in the File Name search field
    Then I should see 2 rows in the files table
    And all visible file names should contain "members"

  Scenario: Search files by Date Loaded
    When I enter "2026-01" in the Date Loaded search field
    Then I should see 3 rows in the files table

  Scenario: Search returns no results
    When I enter "nonexistent" in the File Name search field
    Then I should see 0 rows in the files table
    And I should see a "No files found" message

  Scenario: Clear search restores all files
    When I enter "members" in the File Name search field
    And I clear the File Name search field
    Then I should see 5 rows in the files table
