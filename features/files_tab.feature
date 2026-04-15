Feature: Files Tab
  As a user
  I want to view, search, and sort previously uploaded files
  So that I can track upload history

  # FR-FIL-01, FR-FIL-02
  Scenario: Display uploaded files table
    Given the following files have been uploaded:
      | file_name        | file_type   | status   | uploaded_at         |
      | members.csv      | Members     | complete | 2026-04-01 10:00:00 |
      | conditions.csv   | Conditions  | complete | 2026-04-02 11:00:00 |
      | medications.csv  | Medications | partial  | 2026-04-03 12:00:00 |
    When I visit the Files tab
    Then I should see a table with columns "File Name", "File Type", "Date Loaded", "Status"
    And I should see 3 rows in the uploaded files table

  # FR-FIL-01
  Scenario: Paginated files table
    Given 30 files have been uploaded
    When I visit the Files tab
    Then I should see 25 rows in the uploaded files table
    And I should see pagination controls

  # FR-FIL-04
  Scenario: Sort files by file name
    Given multiple files have been uploaded
    When I visit the Files tab
    And I sort by "File Name" ascending
    Then the files should be sorted alphabetically by name

  Scenario: Sort files by date loaded
    Given multiple files have been uploaded
    When I visit the Files tab
    And I sort by "Date Loaded" descending
    Then the most recently uploaded file should appear first

  # FR-FIL-03
  Scenario: Search files by file name
    Given the following files have been uploaded:
      | file_name        | file_type  | status   |
      | members_2024.csv | Members    | complete |
      | conditions.csv   | Conditions | complete |
    When I visit the Files tab
    And I search for "members" in the files table
    Then I should see "members_2024.csv" in the results
    And I should not see "conditions.csv" in the results

  Scenario: Search files by status
    Given the following files have been uploaded:
      | file_name      | file_type | status   |
      | complete.csv   | Members   | complete |
      | partial.csv    | Members   | partial  |
    When I visit the Files tab
    And I search for "partial" in the files table
    Then I should see "partial.csv" in the results
    And I should not see "complete.csv" in the results
