-- Project 3: The Data Warehouse
-- DML: Inserting Dummy Records
-- DecodeLabs Internship | Batch 2026

USE decodelabs;

-- Insert multiple intern records in a single batch statement
INSERT INTO Interns (InternID, FirstName, LastName, Email)
VALUES
  (1, 'FirstName', 'LastName', 'email1@decodelabs.com'),
  (2, 'FirstName', 'LastName', 'email2@decodelabs.com'),
  (3, 'FirstName', 'LastName', 'email3@decodelabs.com');
