-- =====================================================
-- LOST AND FOUND DATABASE SCHEMA
-- Database Management System Mini Project
-- 3NF Compliant Schema with 5+ Entities
-- =====================================================

DROP DATABASE IF EXISTS lostandfounddb;
CREATE DATABASE lostandfounddb;
USE lostandfounddb;

-- =====================================================
-- TABLE 1: DEPARTMENT
-- =====================================================
CREATE TABLE Department (
    Dept_ID INT PRIMARY KEY AUTO_INCREMENT,
    Dept_Name VARCHAR(100) NOT NULL UNIQUE,
    Building VARCHAR(100)
);

-- =====================================================
-- TABLE 2: LOCATION
-- =====================================================
CREATE TABLE Location (
    Location_ID INT PRIMARY KEY AUTO_INCREMENT,
    Building_Name VARCHAR(100) NOT NULL,
    Floor VARCHAR(10),
    Room_Number VARCHAR(20)
);

-- =====================================================
-- TABLE 3: CATEGORY
-- =====================================================
CREATE TABLE Category (
    Category_ID INT PRIMARY KEY AUTO_INCREMENT,
    Category_Name VARCHAR(50) NOT NULL UNIQUE,
    Description TEXT
);

-- =====================================================
-- TABLE 4: ADMIN
-- =====================================================
CREATE TABLE Admin (
    Admin_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL,
    Role VARCHAR(30) DEFAULT 'Admin',
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- TABLE 5: USER
-- =====================================================
CREATE TABLE User (
    User_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(15),
    Role VARCHAR(30) DEFAULT 'Student',
    Password VARCHAR(255) NOT NULL,
    Dept_ID INT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID) ON DELETE SET NULL
);

-- =====================================================
-- TABLE 6: FOUND_ITEM
-- =====================================================
CREATE TABLE Found_Item (
    Item_ID INT PRIMARY KEY AUTO_INCREMENT,
    Item_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Found_Date DATE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Available',
    Location_ID INT,
    Category_ID INT,
    Found_By INT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Location_ID) REFERENCES Location(Location_ID) ON DELETE SET NULL,
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID) ON DELETE SET NULL,
    FOREIGN KEY (Found_By) REFERENCES User(User_ID) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 7: LOST_ITEM
-- =====================================================
CREATE TABLE Lost_Item (
    Lost_ID INT PRIMARY KEY AUTO_INCREMENT,
    Item_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Lost_Date DATE NOT NULL,
    Status VARCHAR(20) DEFAULT 'Active',
    Location_ID INT,
    Category_ID INT,
    Lost_By INT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Location_ID) REFERENCES Location(Location_ID) ON DELETE SET NULL,
    FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID) ON DELETE SET NULL,
    FOREIGN KEY (Lost_By) REFERENCES User(User_ID) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 8: CLAIM
-- =====================================================
CREATE TABLE Claim (
    Claim_ID INT PRIMARY KEY AUTO_INCREMENT,
    Item_ID INT NOT NULL,
    Claimed_By INT NOT NULL,
    Claim_Date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Claim_Status VARCHAR(20) DEFAULT 'Pending',
    Verification_Details TEXT,
    FOREIGN KEY (Item_ID) REFERENCES Found_Item(Item_ID) ON DELETE CASCADE,
    FOREIGN KEY (Claimed_By) REFERENCES User(User_ID) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 9: NOTIFICATION
-- =====================================================
CREATE TABLE Notification (
    Notification_ID INT PRIMARY KEY AUTO_INCREMENT,
    User_ID INT,
    Message TEXT NOT NULL,
    Status VARCHAR(20) DEFAULT 'Unread',
    Date_Time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Notification_Type VARCHAR(30) DEFAULT 'General',
    FOREIGN KEY (User_ID) REFERENCES User(User_ID) ON DELETE CASCADE
);

-- =====================================================
-- TABLE 10: DB_USER_MANAGEMENT (For User Privileges GUI)
-- =====================================================
CREATE TABLE DB_User_Management (
    DB_User_ID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) NOT NULL UNIQUE,
    User_Role VARCHAR(30) NOT NULL,
    Privileges TEXT,
    Created_By INT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Created_By) REFERENCES Admin(Admin_ID) ON DELETE SET NULL
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================
CREATE INDEX idx_found_status ON Found_Item(Status);
CREATE INDEX idx_lost_status ON Lost_Item(Status);
CREATE INDEX idx_claim_status ON Claim(Claim_Status);
CREATE INDEX idx_notification_status ON Notification(Status);
CREATE INDEX idx_user_email ON User(Email);
CREATE INDEX idx_found_date ON Found_Item(Found_Date);

-- =====================================================
-- END OF SCHEMA
-- =====================================================
