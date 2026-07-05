-- Project 3: The Data Warehouse
-- DDL: Database and Table Creation
-- DecodeLabs Internship | Batch 2026

-- Create the database
CREATE DATABASE IF NOT EXISTS decodelabs;
USE decodelabs;

-- Create the Interns table with integrity constraints
CREATE TABLE Interns (
    InternID  INT PRIMARY KEY,               -- Uniquely identifies each intern
    FirstName VARCHAR(50) NOT NULL,          -- Cannot be empty
    LastName  VARCHAR(50) NOT NULL,          -- Cannot be empty
    Email     VARCHAR(100) UNIQUE NOT NULL   -- Must be unique and non-empty
);
