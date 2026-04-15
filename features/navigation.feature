Feature: Application Navigation
  As a user
  I want to navigate between Files and Data tabs
  So that I can manage uploads and view member data

  Scenario: User sees two navigation tabs
    When I visit the homepage
    Then I should see a "Files" tab
    And I should see a "Data" tab

  Scenario: Files tab is the default view
    When I visit the homepage
    Then the "Files" tab should be active

  Scenario: User switches to Data tab
    Given I am on the Files tab
    When I click the "Data" tab
    Then the "Data" tab should be active
    And I should see the members table

  Scenario: User switches back to Files tab
    Given I am on the Data tab
    When I click the "Files" tab
    Then the "Files" tab should be active
    And I should see the file upload form
