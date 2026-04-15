Feature: Upload Progress & Resumability
  As a user
  I want to see upload progress and be able to cancel or resume uploads
  So that I have control over long-running uploads and can recover from interruptions

  Background:
    Given I am on the Files tab

  # --- Progress Indicator ---

  Scenario: Progress indicator is shown during file upload
    Given I have a valid Members CSV file with 500 rows
    When I select "Members" as the file type
    And I upload the file
    Then I should see a progress indicator
    And the progress indicator should show the number of rows processed
    And the progress indicator should update as rows are processed

  Scenario: Progress shows percentage complete
    Given I have a valid Members CSV file with 200 rows
    When I select "Members" as the file type
    And I upload the file
    Then the progress indicator should display a percentage
    And the percentage should reach 100% when processing completes

  Scenario: Progress indicator disappears after successful upload
    Given I have a valid Members CSV file with 10 rows
    When I select "Members" as the file type
    And I upload the file
    And all rows have been processed
    Then the progress indicator should no longer be visible
    And I should see a success message "File uploaded successfully"

  # --- Cancel Upload ---

  Scenario: User cancels an in-progress upload
    Given I have a valid Members CSV file with 1000 rows
    When I select "Members" as the file type
    And I upload the file
    And I click the "Cancel" button while processing is in progress
    Then processing should stop
    And I should see a message "Upload cancelled"
    And the rows processed before cancellation should be persisted in the database

  Scenario: Cancel button is visible during processing
    Given I have a valid Members CSV file with 500 rows
    When I select "Members" as the file type
    And I upload the file
    Then I should see a "Cancel" button next to the progress indicator

  Scenario: Cancel button is not visible when no upload is in progress
    Then I should not see a "Cancel" button

  # --- Upload Metadata & Status ---

  Scenario: Completed upload shows "complete" status in files table
    Given I have a valid Members CSV file with 10 rows named "members_full.csv"
    When I upload the file as "Members"
    And all rows have been processed
    Then the files table should contain a row with:
      | File Name        | Status   |
      | members_full.csv | complete |

  Scenario: Cancelled upload shows "partial" status in files table
    Given I have a valid Members CSV file with 1000 rows named "members_big.csv"
    When I upload the file as "Members"
    And I cancel the upload after 200 rows have been processed
    Then the files table should contain a row with:
      | File Name        | Status  |
      | members_big.csv  | partial |

  Scenario: Failed upload shows "failed" status in files table
    Given I have a Members CSV file with 500 rows where row 250 causes a processing error
    When I upload the file as "Members"
    Then the files table should contain a row with:
      | File Name | Status |
      | test.csv  | failed |
    And 249 rows should be persisted in the database

  Scenario: Upload metadata stores last processed row
    Given I have a valid Members CSV file with 1000 rows
    When I upload the file as "Members"
    And I cancel the upload after 350 rows have been processed
    Then the upload record should store last processed row as 350
    And the upload record should store total row count as 1000

  # --- Resume Upload ---

  Scenario: Resume button is shown for partial uploads
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    When I am on the Files tab
    Then I should see a "Resume" button for "members_big.csv"

  Scenario: Resume button is shown for failed uploads
    Given a failed upload exists for "members_err.csv" with 249 of 500 rows processed
    When I am on the Files tab
    Then I should see a "Resume" button for "members_err.csv"

  Scenario: No resume button for completed uploads
    Given a completed upload exists for "members_done.csv"
    When I am on the Files tab
    Then I should not see a "Resume" button for "members_done.csv"

  Scenario: Resuming a partial upload continues from the last processed row
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    And the original file "members_big.csv" is available
    When I click "Resume" for "members_big.csv"
    Then processing should start from row 201
    And I should see a progress indicator starting at 200 of 1000
    And previously processed rows should not be re-processed

  Scenario: Successfully resuming completes the upload
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    And the original file "members_big.csv" is available
    When I click "Resume" for "members_big.csv"
    And all remaining rows are processed
    Then the upload status should change to "complete"
    And 1000 total rows should be persisted in the database

  Scenario: Cancelling a resumed upload updates the last processed row
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    And the original file "members_big.csv" is available
    When I click "Resume" for "members_big.csv"
    And I cancel the upload after 150 more rows have been processed
    Then the upload record should store last processed row as 350
    And the upload status should remain "partial"
    And 350 total rows should be persisted in the database

  # --- Error During Processing ---

  Scenario: Error during processing saves progress and marks upload as failed
    Given I have a Members CSV with 500 rows where row 300 triggers a database error
    When I upload the file as "Members"
    Then processing should stop at row 300
    And 299 rows should be persisted in the database
    And the upload status should be "failed"
    And I should see an error message indicating what went wrong
    And the upload record should store last processed row as 299

  Scenario: Resume a failed upload skips the error row and continues
    Given a failed upload exists for "members_err.csv" that failed at row 300
    And the original file "members_err.csv" is available
    When I click "Resume" for "members_err.csv"
    Then processing should start from row 300
    And if row 300 still fails, it should be logged and skipped
    And processing should continue with row 301

  # --- Edge Cases ---

  Scenario: Resume is not possible if the original file has been removed
    Given a partial upload exists for "members_lost.csv" with 200 of 1000 rows processed
    And the original file is no longer available on the server
    When I click "Resume" for "members_lost.csv"
    Then I should see an error message "Original file not found. Please re-upload the file."

  Scenario: Re-uploading the same file after partial upload offers to resume
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    When I select "Members" as the file type
    And I upload a file named "members_big.csv"
    Then I should be prompted to "Resume from row 201" or "Start over"

  Scenario: Choosing "Start over" on re-upload clears previous data and starts fresh
    Given a partial upload exists for "members_big.csv" with 200 of 1000 rows processed
    When I select "Members" as the file type
    And I upload a file named "members_big.csv"
    And I choose "Start over"
    Then the previous partial upload data should be cleared
    And processing should start from row 1
