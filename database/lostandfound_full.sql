-- =====================================================
-- LOST AND FOUND - FULL SQL (schema + sample data + functions + procedures + triggers)
-- Save this as lostfound_full.sql and run:
-- mysql -u root -p < lostfound_full.sql
-- =====================================================

DROP DATABASE IF EXISTS lostandfounddb;
CREATE DATABASE lostandfounddb;
USE lostandfounddb;

-- =====================================================
-- SCHEMA
-- =====================================================

-- Department
CREATE TABLE Department (
    Dept_ID INT PRIMARY KEY AUTO_INCREMENT,
    Dept_Name VARCHAR(100) NOT NULL UNIQUE,
    Building VARCHAR(100)
);

-- Location
CREATE TABLE Location (
    Location_ID INT PRIMARY KEY AUTO_INCREMENT,
    Building_Name VARCHAR(100) NOT NULL,
    Floor VARCHAR(10),
    Room_Number VARCHAR(20)
);

-- Category
CREATE TABLE Category (
    Category_ID INT PRIMARY KEY AUTO_INCREMENT,
    Category_Name VARCHAR(50) NOT NULL UNIQUE,
    Description TEXT
);

-- Admin
CREATE TABLE Admin (
    Admin_ID INT PRIMARY KEY AUTO_INCREMENT,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password VARCHAR(255) NOT NULL,
    Role VARCHAR(30) DEFAULT 'Admin',
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User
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

-- Found_Item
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

-- Lost_Item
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

-- Claim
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

-- Notification
CREATE TABLE Notification (
    Notification_ID INT PRIMARY KEY AUTO_INCREMENT,
    User_ID INT,
    Message TEXT NOT NULL,
    Status VARCHAR(20) DEFAULT 'Unread',
    Date_Time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Notification_Type VARCHAR(30) DEFAULT 'General',
    FOREIGN KEY (User_ID) REFERENCES User(User_ID) ON DELETE CASCADE
);

-- DB_User_Management
CREATE TABLE DB_User_Management (
    DB_User_ID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) NOT NULL UNIQUE,
    User_Role VARCHAR(30) NOT NULL,
    Privileges TEXT,
    Created_By INT,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Created_By) REFERENCES Admin(Admin_ID) ON DELETE SET NULL
);

-- Indexes
CREATE INDEX idx_found_status ON Found_Item(Status);
CREATE INDEX idx_lost_status ON Lost_Item(Status);
CREATE INDEX idx_claim_status ON Claim(Claim_Status);
CREATE INDEX idx_notification_status ON Notification(Status);
CREATE INDEX idx_user_email ON User(Email);
CREATE INDEX idx_found_date ON Found_Item(Found_Date);

-- =====================================================
-- SAMPLE DATA
-- =====================================================

INSERT INTO Department (Dept_Name, Building) VALUES
('Computer Science', 'Engineering Block A'),
('Electronics', 'Engineering Block B'),
('Mechanical', 'Engineering Block C'),
('Civil Engineering', 'Engineering Block D'),
('Business Administration', 'Management Block'),
('Arts and Design', 'Creative Arts Building'),
('Mathematics', 'Science Block');

INSERT INTO Location (Building_Name, Floor, Room_Number) VALUES
('Library', '1', 'Reading Room 101'),
('Library', '2', 'Study Area 205'),
('Cafeteria', 'Ground', 'Main Hall'),
('Engineering Block A', '3', 'Lab 301'),
('Engineering Block A', '2', 'Classroom 201'),
('Sports Complex', '1', 'Locker Room'),
('Auditorium', 'Ground', 'Main Hall'),
('Parking Lot', 'Ground', 'Section B'),
('Admin Building', '1', 'Reception'),
('Hostel Block', '2', 'Common Room');

INSERT INTO Category (Category_Name, Description) VALUES
('Electronics', 'Mobile phones, laptops, tablets, chargers'),
('Documents', 'ID cards, certificates, papers, books'),
('Personal Items', 'Wallets, keys, bags, clothing'),
('Jewelry', 'Watches, rings, chains, bracelets'),
('Sports Equipment', 'Balls, rackets, gym accessories'),
('Stationery', 'Pens, notebooks, calculators'),
('Others', 'Miscellaneous items');

-- Admins (passwords hashed example; for local testing you can replace with plain text)
INSERT INTO Admin (First_Name, Last_Name, Email, Password, Role) VALUES
('John', 'Administrator', 'admin@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Super Admin'),
('Sarah', 'Manager', 'manager@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Admin'),
('Mike', 'Support', 'support@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Support Staff');

-- Users (passwords hashed example)
INSERT INTO User (First_Name, Last_Name, Email, Phone, Role, Password, Dept_ID) VALUES
('Aarav', 'Sharma', 'aarav@university.edu', '9876543210', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 1),
('Priya', 'Patel', 'priya@university.edu', '9876543211', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 2),
('Rohan', 'Kumar', 'rohan@university.edu', '9876543212', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 1),
('Ananya', 'Singh', 'ananya@university.edu', '9876543213', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 3),
('Vikram', 'Reddy', 'vikram@university.edu', '9876543214', 'Faculty', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 1),
('Neha', 'Gupta', 'neha@university.edu', '9876543215', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 5),
('Arjun', 'Mehta', 'arjun@university.edu', '9876543216', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 2),
('Divya', 'Iyer', 'divya@university.edu', '9876543217', 'Staff', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 4),
('Karthik', 'Nair', 'karthik@university.edu', '9876543218', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 1),
('Sneha', 'Desai', 'sneha@university.edu', '9876543219', 'Student', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 6);

INSERT INTO Found_Item (Item_Name, Description, Found_Date, Status, Location_ID, Category_ID, Found_By) VALUES
('iPhone 13', 'Black iPhone 13 with cracked screen protector', '2024-11-01', 'Available', 1, 1, 1),
('Student ID Card', 'ID card of Rohan Kumar, CS Department', '2024-11-03', 'Available', 3, 2, 2),
('Blue Backpack', 'Nike blue backpack with laptop inside', '2024-11-05', 'Available', 4, 3, 3),
('Gold Watch', 'Titan gold wristwatch with brown leather strap', '2024-11-07', 'Available', 6, 4, 4),
('Laptop Charger', 'Dell 65W laptop charger', '2024-11-08', 'Available', 5, 1, 1),
('Wallet', 'Brown leather wallet with some cash', '2024-11-09', 'Claimed', 8, 3, 5),
('Scientific Calculator', 'Casio fx-991EX calculator', '2024-11-10', 'Available', 2, 6, 6),
('Umbrella', 'Black folding umbrella', '2024-11-11', 'Available', 7, 7, 7),
('Earphones', 'White Apple AirPods with charging case', '2024-11-12', 'Available', 10, 1, 8),
('Notebook', 'Red spiral notebook with CS notes', '2019-05-15', 'Available', 1, 2, 2);

INSERT INTO Lost_Item (Item_Name, Description, Lost_Date, Status, Location_ID, Category_ID, Lost_By) VALUES
('iPhone', 'Lost black iPhone somewhere in library', '2024-10-30', 'Active', 1, 1, 3),
('ID Card', 'Lost my student ID card', '2024-11-02', 'Active', 3, 2, 1),
('Blue Bag', 'Lost my blue backpack with books', '2024-11-04', 'Matched', 4, 3, 4),
('Watch', 'Lost gold watch in sports complex', '2024-11-06', 'Active', 6, 4, 5),
('Charger', 'Lost laptop charger in classroom', '2024-11-07', 'Active', 5, 1, 6),
('Wallet', 'Lost brown wallet in parking lot', '2024-11-08', 'Resolved', 8, 3, 7),
('Calculator', 'Lost my calculator in library', '2024-11-09', 'Active', 2, 6, 8),
('Umbrella', 'Black umbrella left in auditorium', '2024-11-10', 'Active', 7, 7, 9),
('AirPods', 'Lost white AirPods in hostel', '2024-11-11', 'Active', 10, 1, 10);

INSERT INTO Claim (Item_ID, Claimed_By, Claim_Status, Verification_Details) VALUES
(1, 3, 'Pending', 'Can provide IMEI number and unlock pattern'),
(2, 1, 'Approved', 'Verified with department records'),
(3, 4, 'Pending', 'Can describe contents of the bag'),
(4, 5, 'Pending', 'Have purchase receipt'),
(6, 7, 'Approved', 'Showed driving license from wallet'),
(7, 8, 'Rejected', 'Could not verify serial number');

INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type) VALUES
(1, 'Your registration is successful!', 'Read', '2024-11-01 10:00:00', 'System'),
(3, 'A found item matching \"iPhone\" was added on November 01, 2024', 'Unread', '2024-11-01 14:30:00', 'Match'),
(1, 'Your claim for \"Student ID Card\" has been approved', 'Read', '2024-11-03 16:00:00', 'Claim'),
(4, 'Someone claimed the item \"Blue Backpack\" that you found', 'Unread', '2024-11-05 11:00:00', 'Claim'),
(7, 'Your claim for \"Wallet\" has been approved', 'Read', '2024-11-09 15:30:00', 'Claim'),
(2, 'New items added to the marketplace for donation', 'Unread', '2024-11-10 09:00:00', 'General'),
(5, 'Your found item \"Gold Watch\" has a pending claim', 'Unread', '2024-11-07 12:00:00', 'Claim'),
(8, 'Your claim for \"Scientific Calculator\" was rejected', 'Unread', '2024-11-11 14:00:00', 'Claim');

INSERT INTO DB_User_Management (Username, User_Role, Privileges, Created_By) VALUES
('admin_user', 'admin', 'ALL PRIVILEGES', 1),
('regular_user', 'regular', 'SELECT, INSERT, UPDATE', 1),
('readonly_user', 'readonly', 'SELECT', 1);

-- =====================================================
-- FUNCTIONS
-- =====================================================
DELIMITER $$
CREATE FUNCTION DaysPassed(found_date DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN DATEDIFF(CURDATE(), found_date);
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION GetUserFoundItemCount(user_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE item_count INT;
    SELECT COUNT(*) INTO item_count
    FROM Found_Item
    WHERE Found_By = user_id;
    RETURN item_count;
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION GetUserLostItemCount(user_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE item_count INT;
    SELECT COUNT(*) INTO item_count
    FROM Lost_Item
    WHERE Lost_By = user_id;
    RETURN item_count;
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION GetClaimApprovalRate()
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    DECLARE total_claims INT;
    DECLARE approved_claims INT;
    DECLARE approval_rate DECIMAL(5,2);
    
    SELECT COUNT(*) INTO total_claims FROM Claim;
    SELECT COUNT(*) INTO approved_claims FROM Claim WHERE Claim_Status = 'Approved';
    
    IF total_claims = 0 THEN
        RETURN 0.00;
    END IF;
    
    SET approval_rate = (approved_claims / total_claims) * 100;
    RETURN approval_rate;
END$$
DELIMITER ;

-- =====================================================
-- PROCEDURES
-- =====================================================
DELIMITER $$
CREATE PROCEDURE UpdateClaimStatus(
    IN p_claim_id INT,
    IN p_status VARCHAR(20)
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_item_name VARCHAR(100);
    
    -- Update the claim status
    UPDATE Claim 
    SET Claim_Status = p_status 
    WHERE Claim_ID = p_claim_id;
    
    -- Get claimant details
    SELECT Claimed_By INTO v_user_id
    FROM Claim
    WHERE Claim_ID = p_claim_id;
    
    -- Get item name
    SELECT Item_Name INTO v_item_name
    FROM Found_Item
    WHERE Item_ID = (SELECT Item_ID FROM Claim WHERE Claim_ID = p_claim_id);
    
    -- Send notification to claimant
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        v_user_id,
        CONCAT('Your claim #', p_claim_id, ' for \"', v_item_name, '\" is now: ', p_status),
        'Unread',
        NOW(),
        'Claim'
    );
    
    SELECT CONCAT('✅ Claim #', p_claim_id, ' updated to ', p_status) AS Result;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE ArchiveOldItems(IN days_threshold INT)
BEGIN
    DECLARE affected_rows INT;
    
    UPDATE Found_Item
    SET Status = 'Archived'
    WHERE DATEDIFF(CURDATE(), Found_Date) > days_threshold
      AND Status = 'Available';
    
    SET affected_rows = ROW_COUNT();
    
    SELECT CONCAT('✅ Archived ', affected_rows, ' items older than ', days_threshold, ' days') AS Result;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE MatchLostAndFoundItems()
BEGIN
    CREATE TEMPORARY TABLE IF NOT EXISTS item_matches AS
    SELECT 
        L.Lost_ID,
        L.Item_Name AS Lost_Item,
        L.Lost_By,
        F.Item_ID,
        F.Item_Name AS Found_Item,
        F.Found_By,
        L.Category_ID,
        DATEDIFF(F.Found_Date, L.Lost_Date) AS Date_Difference
    FROM Lost_Item L
    JOIN Found_Item F ON L.Category_ID = F.Category_ID
    WHERE L.Status = 'Active'
      AND F.Status = 'Available'
      AND L.Item_Name LIKE CONCAT('%', F.Item_Name, '%')
      AND ABS(DATEDIFF(F.Found_Date, L.Lost_Date)) <= 30;
    
    SELECT * FROM item_matches;
    DROP TEMPORARY TABLE IF EXISTS item_matches;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE GetUserActivityReport(IN user_id INT)
BEGIN
    SELECT 
        U.User_ID,
        CONCAT(U.First_Name, ' ', U.Last_Name) AS Full_Name,
        U.Email,
        U.Role,
        D.Dept_Name,
        GetUserFoundItemCount(user_id) AS Total_Found_Items,
        GetUserLostItemCount(user_id) AS Total_Lost_Items,
        (SELECT COUNT(*) FROM Claim WHERE Claimed_By = user_id) AS Total_Claims,
        (SELECT COUNT(*) FROM Notification WHERE User_ID = user_id AND Status = 'Unread') AS Unread_Notifications
    FROM User U
    LEFT JOIN Department D ON U.Dept_ID = D.Dept_ID
    WHERE U.User_ID = user_id;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE BulkNotifyUsers(
    IN p_message TEXT,
    IN p_notification_type VARCHAR(30)
)
BEGIN
    DECLARE affected_users INT;
    
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT 
        User_ID,
        p_message,
        'Unread',
        NOW(),
        p_notification_type
    FROM User;
    
    SET affected_users = ROW_COUNT();
    
    SELECT CONCAT('✅ Sent notification to ', affected_users, ' users') AS Result;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE GetDashboardStats()
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM Found_Item WHERE Status = 'Available') AS Available_Found_Items,
        (SELECT COUNT(*) FROM Found_Item WHERE Status = 'Claimed') AS Claimed_Items,
        (SELECT COUNT(*) FROM Lost_Item WHERE Status = 'Active') AS Active_Lost_Items,
        (SELECT COUNT(*) FROM Claim WHERE Claim_Status = 'Pending') AS Pending_Claims,
        (SELECT COUNT(*) FROM Claim WHERE Claim_Status = 'Approved') AS Approved_Claims,
        (SELECT COUNT(*) FROM User) AS Total_Users,
        (SELECT AVG(DATEDIFF(CURDATE(), Found_Date)) FROM Found_Item WHERE Status = 'Available') AS Avg_Days_Unclaimed,
        GetClaimApprovalRate() AS Claim_Approval_Rate;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE CreateDBUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_role VARCHAR(30)
)
BEGIN
    DECLARE sql_stmt VARCHAR(500);
    
    SET @sql_create = CONCAT('CREATE USER IF NOT EXISTS ''', p_username, '''@''localhost'' IDENTIFIED BY ''', p_password, '''');
    PREPARE stmt FROM @sql_create;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
    
    IF p_role = 'admin' THEN
        SET @sql_grant = CONCAT('GRANT ALL PRIVILEGES ON lostandfounddb.* TO ''', p_username, '''@''localhost''');
    ELSEIF p_role = 'regular' THEN
        SET @sql_grant = CONCAT('GRANT SELECT, INSERT, UPDATE ON lostandfounddb.* TO ''', p_username, '''@''localhost''');
    ELSE
        SET @sql_grant = CONCAT('GRANT SELECT ON lostandfounddb.* TO ''', p_username, '''@''localhost''');
    END IF;
    
    PREPARE stmt FROM @sql_grant;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
    
    FLUSH PRIVILEGES;
    
    INSERT INTO DB_User_Management (Username, User_Role, Privileges, Created_By)
    VALUES (p_username, p_role, 
            CASE 
                WHEN p_role = 'admin' THEN 'ALL PRIVILEGES'
                WHEN p_role = 'regular' THEN 'SELECT, INSERT, UPDATE'
                ELSE 'SELECT'
            END,
            1);
    
    SELECT CONCAT('✅ User ', p_username, ' created with ', p_role, ' privileges') AS Result;
END$$
DELIMITER ;

-- =====================================================
-- TRIGGERS
-- =====================================================
DELIMITER $$
CREATE TRIGGER notify_found_item_match
AFTER INSERT ON Found_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT 
        Lost_By, 
        CONCAT('A found item matching \"', NEW.Item_Name, '\" was added on ', DATE_FORMAT(NEW.Found_Date, '%M %d, %Y')),
        'Unread',
        NOW(),
        'Match'
    FROM Lost_Item
    WHERE Item_Name LIKE CONCAT('%', NEW.Item_Name, '%')
      AND Status = 'Active'
      AND Category_ID = NEW.Category_ID;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER update_item_status_on_claim
AFTER UPDATE ON Claim
FOR EACH ROW
BEGIN
    IF NEW.Claim_Status = 'Approved' AND OLD.Claim_Status != 'Approved' THEN
        UPDATE Found_Item 
        SET Status = 'Claimed' 
        WHERE Item_ID = NEW.Item_ID;
        
        INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
        SELECT 
            Found_By,
            CONCAT('The item \"', Item_Name, '\" you found has been claimed and approved'),
            'Unread',
            NOW(),
            'Claim'
        FROM Found_Item
        WHERE Item_ID = NEW.Item_ID;
    END IF;
    
    IF NEW.Claim_Status = 'Rejected' AND OLD.Claim_Status != 'Rejected' THEN
        INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
        VALUES (
            NEW.Claimed_By,
            CONCAT('Your claim #', NEW.Claim_ID, ' has been rejected'),
            'Unread',
            NOW(),
            'Claim'
        );
    END IF;
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER log_found_item_deletion
BEFORE DELETE ON Found_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        OLD.Found_By, 
        CONCAT('Your found item \"', OLD.Item_Name, '\" was removed from the system'),
        'Unread',
        NOW(),
        'System'
    );
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER log_lost_item_deletion
BEFORE DELETE ON Lost_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        OLD.Lost_By,
        CONCAT('Your lost item report for \"', OLD.Item_Name, '\" has been removed'),
        'Unread',
        NOW(),
        'System'
    );
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER notify_new_claim
AFTER INSERT ON Claim
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT 
        Found_By,
        CONCAT('Someone claimed the item \"', Item_Name, '\" that you found'),
        'Unread',
        NOW(),
        'Claim'
    FROM Found_Item
    WHERE Item_ID = NEW.Item_ID;
    
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        NEW.Claimed_By,
        CONCAT('Your claim #', NEW.Claim_ID, ' has been submitted and is under review'),
        'Unread',
        NOW(),
        'Claim'
    );
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER check_old_items
BEFORE UPDATE ON Found_Item
FOR EACH ROW
BEGIN
    IF DATEDIFF(CURDATE(), NEW.Found_Date) > 1460 AND NEW.Status = 'Available' THEN
        SET NEW.Status = 'Ready for Donation';
    END IF;
END$$
DELIMITER ;

-- =====================================================
-- VERIFICATION QUERIES (optional)
-- =====================================================
SELECT 
    (SELECT COUNT(*) FROM Department) AS Departments,
    (SELECT COUNT(*) FROM Location) AS Locations,
    (SELECT COUNT(*) FROM Category) AS Categories,
    (SELECT COUNT(*) FROM Admin) AS Admins,
    (SELECT COUNT(*) FROM User) AS Users,
    (SELECT COUNT(*) FROM Found_Item) AS Found_Items,
    (SELECT COUNT(*) FROM Lost_Item) AS Lost_Items,
    (SELECT COUNT(*) FROM Claim) AS Claims,
    (SELECT COUNT(*) FROM Notification) AS Notifications;

-- =====================================================
-- END OF FILE
-- =====================================================