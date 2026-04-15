# EasyHealth Requirements Document

## 1. Functional Requirements

### 1.1 File Upload

| ID | Requirement |
|----|-------------|
| FR-UPL-01 | The system shall allow users to select a file type (Members, Conditions, or Medications) before uploading. |
| FR-UPL-02 | The system shall allow users to upload a CSV file from their local computer for the selected file type. |
| FR-UPL-03 | The system shall validate the uploaded file format is CSV. |
| FR-UPL-04 | The system shall validate that CSV column headings match the expected layout for the selected file type. |
| FR-UPL-05 | The system shall validate that required fields are present in each record. |
| FR-UPL-06 | The system shall display distinct error messages for: improper format, incorrect headings, and records missing required fields. |
| FR-UPL-07 | Upon successful validation, the system shall persist all records to the database. |
| FR-UPL-08 | The system shall record the file name and date loaded for each uploaded file. |

### 1.2 File Layouts

#### 1.2.1 Members CSV

| Column | Format | Required |
|--------|--------|----------|
| Member ID | 8-digit alphanumeric | Yes |
| First Name | string | Yes |
| Last Name | string | Yes |
| Date of Birth | date | Yes |
| Gender | value set: M, F, U | Yes |
| Language | value set: English, Spanish, Other | No |
| Phone | xxx-xxx-xxxx | Yes |
| Address 1 | string | Yes |
| Address 2 | string | No |
| City | string | Yes |
| State | 2-letter abbreviation | Yes |
| Zip | xxxxx (5 digits) | Yes |
| Email | handle@domain.xxx | No |

#### 1.2.2 Conditions CSV

| Column | Format | Required |
|--------|--------|----------|
| Member ID | alphanumeric | Yes |
| Diagnosis | string | Yes |
| Code | ICD-10 | Yes |
| Active | boolean | No (assume false if blank) |

#### 1.2.3 Medications CSV

| Column | Format | Required |
|--------|--------|----------|
| Member ID | alphanumeric | Yes |
| Medication | string | Yes |
| Code | NDC | Yes |
| Dosage | string | No |
| Route | string | No |
| Frequency | string | No |

### 1.3 Duplicate Handling

| ID | Requirement |
|----|-------------|
| FR-DUP-01 | The system shall detect duplicate Members by Member ID and overwrite the existing record. |
| FR-DUP-02 | The system shall detect duplicate Members by the combination of First Name + Last Name + Date of Birth + Gender and overwrite the existing record. |
| FR-DUP-03 | When a duplicate member is overwritten, associated Conditions and Medications from the new file shall replace the old data. |

### 1.3.1 Referential Integrity

| ID | Requirement |
|----|-------------|
| FR-REF-01 | Conditions and Medications CSV rows reference Members by Member ID. The referenced Member must already exist in the database. |
| FR-REF-02 | If a Condition or Medication row references a non-existent Member ID, the row shall be rejected with an error message. |
| FR-REF-03 | Members must be uploaded before Conditions or Medications that reference them. |

### 1.3.2 Re-upload Detection

| ID | Requirement |
|----|-------------|
| FR-RUP-01 | The system shall store metadata for each uploaded file (file name, file type, date, row counts, last processed row). |
| FR-RUP-02 | When a user uploads a file with the same name and type as a previous upload, the system shall notify the user that this file was uploaded before. |
| FR-RUP-03 | If the previous upload was partial (interrupted or failed), the system shall ask the user whether to resume from where it stopped or start over. |
| FR-RUP-04 | The system does not store the uploaded file itself — the user re-selects the file from their local machine. |

### 1.4 Files Tab (UI)

| ID | Requirement |
|----|-------------|
| FR-FIL-01 | The system shall display a paginated table of previously uploaded files. |
| FR-FIL-02 | The table shall include columns: File Name, File Type, Date Loaded, Status. Phase 2 adds a Resume action for partial uploads. |
| FR-FIL-03 | Each column shall be searchable. |
| FR-FIL-04 | Each column shall be sortable. |

### 1.5 Data Tab (UI)

| ID | Requirement |
|----|-------------|
| FR-DAT-01 | The system shall display a paginated table of Members. |
| FR-DAT-02 | The table shall include columns: Member ID, First Name, Last Name, Date of Birth, Gender, Phone, Address, Date Loaded. |
| FR-DAT-03 | The Address column shall format as: `Address 1 Address 2, City, ST xxxxx`. |
| FR-DAT-04 | The system shall provide reasonable search filters for the members table. |
| FR-DAT-05 | Each row shall have an Edit icon/option that opens a Member Detail modal. |
| FR-DAT-06 | The Member Detail modal shall display all Member fields including associated Conditions and Medications. |
| FR-DAT-07 | The Member Detail modal shall organize content into tabs: Member Info, Conditions, Medications. |
| FR-DAT-08 | The Conditions tab shall display a read-only table of the member's conditions (Diagnosis, Code, Active). |
| FR-DAT-09 | The Medications tab shall display a read-only table of the member's medications (Medication, Code, Dosage, Route, Frequency). |
| FR-DAT-10 | Conditions and Medications tabs shall not be clickable/editable in the initial release. |

### 1.6 Data Validation

| ID | Requirement |
|----|-------------|
| FR-VAL-01 | Member ID must be exactly 8 alphanumeric characters. |
| FR-VAL-02 | Gender must be one of: M, F, U. |
| FR-VAL-03 | Language (if provided) must be one of: English, Spanish, Other. |
| FR-VAL-04 | Phone must match format xxx-xxx-xxxx. |
| FR-VAL-05 | State must be a valid 2-letter US state abbreviation. |
| FR-VAL-06 | Zip must be exactly 5 digits. |
| FR-VAL-07 | Email (if provided) must match handle@domain.xxx format. |
| FR-VAL-08 | Conditions Code must be a valid ICD-10 format. |
| FR-VAL-09 | Medications Code must be a valid NDC format. |
| FR-VAL-10 | Date of Birth must be a valid date. |

### 1.7 Upload Progress & Resumability (Phase 2)

> These requirements are implemented in Phase 2. Phase 1 processes uploads synchronously and stores metadata for re-upload detection (see FR-RUP-01–04).

| ID | Requirement |
|----|-------------|
| FR-PRG-01 | The system shall display a progress indicator during file upload processing, showing the number/percentage of rows processed. |
| FR-PRG-02 | The progress indicator shall update in real time as rows are processed (e.g., via ActionCable/WebSocket or polling). |
| FR-PRG-03 | The system shall provide a Cancel button allowing users to interrupt an in-progress upload at any time. |
| FR-PRG-04 | When a user cancels an upload, all rows processed up to that point shall remain persisted in the database. |
| FR-PRG-05 | The system shall store upload metadata for each file: file name, file type, upload date, total row count, and the last successfully processed row number. |
| FR-PRG-06 | When an upload is interrupted (by user cancellation or an error), the upload record shall be marked with a "partial" status and the last processed row number. |
| FR-PRG-07 | The system shall allow users to resume a partial upload. The user re-selects the file from their local machine; the system resumes from the stored row offset. |
| FR-PRG-08 | The Files tab shall indicate the status of each upload (complete, partial, failed). |
| FR-PRG-09 | For partial uploads, the Files tab shall display a Resume button/icon. |
| FR-PRG-10 | When an error occurs during upload processing, the system shall stop processing, persist all rows processed so far, record the error, and mark the upload as failed with the last successful row number. |
| FR-PRG-11 | The system does not store uploaded files. When resuming, the user re-uploads the file and processing continues from the stored row offset. |

### 1.8 Extra Credit Features

| ID | Requirement |
|----|-------------|
| FR-EXT-01 | Allow Member data to be edited from the Data view modal. |
| FR-EXT-02 | Allow users to choose whether to overwrite or append duplicate Member records. |
| FR-EXT-03 | Provide a row-level error log showing individual records that could not be loaded and the reason (which required fields were missing). |

## 2. Non-Functional Requirements

### 2.1 Performance

| ID | Requirement |
|----|-------------|
| NFR-PERF-01 | Paginated tables shall load within 2 seconds for datasets up to 10,000 members. |
| NFR-PERF-02 | CSV file uploads of up to 10,000 rows shall complete processing within 30 seconds. |
| NFR-PERF-03 | Search and filter operations shall return results within 1 second. |

### 2.2 Usability

| ID | Requirement |
|----|-------------|
| NFR-USE-01 | The application shall use a tabbed interface (Files / Data) for navigation. |
| NFR-USE-02 | Error messages shall clearly indicate the nature and location of the problem. |
| NFR-USE-03 | Tables shall default to a reasonable page size (e.g., 25 rows). |
| NFR-USE-04 | The UI shall be responsive and usable on standard desktop browsers. |

### 2.3 Security

| ID | Requirement |
|----|-------------|
| NFR-SEC-01 | Uploaded files shall be validated server-side; client-side validation alone is insufficient. |
| NFR-SEC-02 | The application shall sanitize all user input to prevent XSS and SQL injection. |
| NFR-SEC-03 | File uploads shall be restricted to CSV format and reasonable file sizes. |

### 2.4 Maintainability

| ID | Requirement |
|----|-------------|
| NFR-MNT-01 | The architecture shall support adding new file types without modifying core upload logic. |
| NFR-MNT-02 | The architecture shall support adding new columns to existing file types. |
| NFR-MNT-03 | The architecture shall support file formats beyond CSV (e.g., XLSX, JSON). |

## 3. Testing Requirements

| ID | Requirement |
|----|-------------|
| TR-01 | A data generation script shall produce realistic dummy data for all three CSV file types. |
| TR-02 | Generated data shall be variegated (diverse names, addresses, conditions, medications). |
| TR-03 | BDD feature files shall cover all functional requirements using Cucumber + Capybara. |
