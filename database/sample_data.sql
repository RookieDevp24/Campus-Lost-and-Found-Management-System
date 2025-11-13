-- =====================================================
-- SAMPLE DATA FOR LOST AND FOUND DATABASE
-- Test data for all tables
-- =====================================================

USE lostandfounddb;

-- =====================================================
-- INSERT DEPARTMENTS
-- =====================================================
INSERT INTO Department (Dept_Name, Building) VALUES
('Computer Science', 'Engineering Block A'),
('Electronics', 'Engineering Block B'),
('Mechanical', 'Engineering Block C'),
('Civil Engineering', 'Engineering Block D'),
('Business Administration', 'Management Block'),
('Arts and Design', 'Creative Arts Building'),
('Mathematics', 'Science Block');

-- =====================================================
-- INSERT LOCATIONS
-- =====================================================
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

-- =====================================================
-- INSERT CATEGORIES
-- =====================================================
INSERT INTO Category (Category_Name, Description) VALUES
('Electronics', 'Mobile phones, laptops, tablets, chargers'),
('Documents', 'ID cards, certificates, papers, books'),
('Personal Items', 'Wallets, keys, bags, clothing'),
('Jewelry', 'Watches, rings, chains, bracelets'),
('Sports Equipment', 'Balls, rackets, gym accessories'),
('Stationery', 'Pens, notebooks, calculators'),
('Others', 'Miscellaneous items');

-- =====================================================
-- INSERT ADMINS
-- =====================================================
INSERT INTO Admin (First_Name, Last_Name, Email, Password, Role) VALUES
('John', 'Administrator', 'admin@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Super Admin'),
('Sarah', 'Manager', 'manager@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Admin'),
('Mike', 'Support', 'support@university.edu', '$2a$10$rX8YKMZKqD0xM5YtJ0Y3t.6vCGYyJZXGZK5mZKqD0xM5YtJ0Y3t.K', 'Support Staff');

-- =====================================================
-- INSERT USERS
-- =====================================================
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

-- =====================================================
-- INSERT FOUND ITEMS
-- =====================================================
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

-- =====================================================
-- INSERT LOST ITEMS
-- =====================================================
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

-- =====================================================
-- INSERT CLAIMS
-- =====================================================
INSERT INTO Claim (Item_ID, Claimed_By, Claim_Status, Verification_Details) VALUES
(1, 3, 'Pending', 'Can provide IMEI number and unlock pattern'),
(2, 1, 'Approved', 'Verified with department records'),
(3, 4, 'Pending', 'Can describe contents of the bag'),
(4, 5, 'Pending', 'Have purchase receipt'),
(6, 7, 'Approved', 'Showed driving license from wallet'),
(7, 8, 'Rejected', 'Could not verify serial number');

-- =====================================================
-- INSERT NOTIFICATIONS
-- =====================================================
INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type) VALUES
(1, 'Your registration is successful!', 'Read', '2024-11-01 10:00:00', 'System'),
(3, 'A found item matching "iPhone" was added on November 01, 2024', 'Unread', '2024-11-01 14:30:00', 'Match'),
(1, 'Your claim for "Student ID Card" has been approved', 'Read', '2024-11-03 16:00:00', 'Claim'),
(4, 'Someone claimed the item "Blue Backpack" that you found', 'Unread', '2024-11-05 11:00:00', 'Claim'),
(7, 'Your claim for "Wallet" has been approved', 'Read', '2024-11-09 15:30:00', 'Claim'),
(2, 'New items added to the marketplace for donation', 'Unread', '2024-11-10 09:00:00', 'General'),
(5, 'Your found item "Gold Watch" has a pending claim', 'Unread', '2024-11-07 12:00:00', 'Claim'),
(8, 'Your claim for "Scientific Calculator" was rejected', 'Unread', '2024-11-11 14:00:00', 'Claim');

-- =====================================================
-- INSERT DB USER MANAGEMENT RECORDS
-- =====================================================
INSERT INTO DB_User_Management (Username, User_Role, Privileges, Created_By) VALUES
('admin_user', 'admin', 'ALL PRIVILEGES', 1),
('regular_user', 'regular', 'SELECT, INSERT, UPDATE', 1),
('readonly_user', 'readonly', 'SELECT', 1);

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================

-- Display all data counts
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
-- END OF SAMPLE DATA
-- =====================================================
