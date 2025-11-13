# Lost and Found System - DBMS Documentation
## Database Management System Mini Project (UE23CS351A)

---

## 1. ER DIAGRAM (5 Entities)

### Entities:

1. **USER**
   - Attributes: User_ID (PK), First_Name, Last_Name, Email, Phone, Role, Password, Dept_ID (FK)
   - Relationships: Reports Lost_Item, Finds Found_Item, Makes Claim, Receives Notification

2. **FOUND_ITEM**
   - Attributes: Item_ID (PK), Item_Name, Description, Found_Date, Status, Location_ID (FK), Category_ID (FK), Found_By (FK)
   - Relationships: Found by User, Has Location, Belongs to Category, Subject of Claim

3. **LOST_ITEM**
   - Attributes: Lost_ID (PK), Item_Name, Description, Lost_Date, Status, Location_ID (FK), Category_ID (FK), Lost_By (FK)
   - Relationships: Reported by User, Has Location, Belongs to Category

4. **CLAIM**
   - Attributes: Claim_ID (PK), Item_ID (FK), Claimed_By (FK), Claim_Date, Claim_Status, Verification_Details
   - Relationships: Made by User, For Found_Item

5. **NOTIFICATION**
   - Attributes: Notification_ID (PK), User_ID (FK), Message, Status, Date_Time, Notification_Type
   - Relationships: Sent to User

### Supporting Entities:

6. **LOCATION**
   - Attributes: Location_ID (PK), Building_Name, Floor, Room_Number
   
7. **CATEGORY**
   - Attributes: Category_ID (PK), Category_Name, Description

8. **DEPARTMENT**
   - Attributes: Dept_ID (PK), Dept_Name, Building

9. **ADMIN**
   - Attributes: Admin_ID (PK), First_Name, Last_Name, Email, Password, Role

---

## 2. RELATIONAL SCHEMA (3NF)

### Department (Dept_ID, Dept_Name, Building)
- **Primary Key**: Dept_ID
- **3NF**: ✓ No transitive dependencies

### User (User_ID, First_Name, Last_Name, Email, Phone, Role, Password, Dept_ID)
- **Primary Key**: User_ID
- **Foreign Key**: Dept_ID → Department(Dept_ID)
- **3NF**: ✓ All non-key attributes depend only on User_ID

### Admin (Admin_ID, First_Name, Last_Name, Email, Password, Role)
- **Primary Key**: Admin_ID
- **3NF**: ✓ No partial or transitive dependencies

### Location (Location_ID, Building_Name, Floor, Room_Number)
- **Primary Key**: Location_ID
- **3NF**: ✓ All attributes depend on Location_ID

### Category (Category_ID, Category_Name, Description)
- **Primary Key**: Category_ID
- **3NF**: ✓ No transitive dependencies

### Found_Item (Item_ID, Item_Name, Description, Found_Date, Status, Location_ID, Category_ID, Found_By)
- **Primary Key**: Item_ID
- **Foreign Keys**: 
  - Location_ID → Location(Location_ID)
  - Category_ID → Category(Category_ID)
  - Found_By → User(User_ID)
- **3NF**: ✓ All non-key attributes depend only on Item_ID

### Lost_Item (Lost_ID, Item_Name, Description, Lost_Date, Status, Location_ID, Category_ID, Lost_By)
- **Primary Key**: Lost_ID
- **Foreign Keys**:
  - Location_ID → Location(Location_ID)
  - Category_ID → Category(Category_ID)
  - Lost_By → User(User_ID)
- **3NF**: ✓ All non-key attributes depend only on Lost_ID

### Claim (Claim_ID, Item_ID, Claimed_By, Claim_Date, Claim_Status, Verification_Details)
- **Primary Key**: Claim_ID
- **Foreign Keys**:
  - Item_ID → Found_Item(Item_ID)
  - Claimed_By → User(User_ID)
- **3NF**: ✓ No transitive dependencies

### Notification (Notification_ID, User_ID, Message, Status, Date_Time, Notification_Type)
- **Primary Key**: Notification_ID
- **Foreign Key**: User_ID → User(User_ID)
- **3NF**: ✓ All attributes depend on Notification_ID

---

## 3. NORMALIZATION PROOF (3NF)

### Third Normal Form Requirements:
1. ✓ All tables are in 2NF (no partial dependencies on composite keys)
2. ✓ No transitive dependencies (non-key attributes don't depend on other non-key attributes)
3. ✓ All foreign key relationships are properly defined
4. ✓ Each table has a single-column primary key
5. ✓ No redundant data storage

**Example**: User table
- Before: User(User_ID, First_Name, Email, Dept_Name, Building)
  - Problem: Building depends on Dept_Name (transitive dependency)
- After: 
  - User(User_ID, First_Name, Email, Dept_ID)
  - Department(Dept_ID, Dept_Name, Building)
  - **Result**: 3NF achieved ✓

---

## 4. DATABASE USERS & PRIVILEGES

### User Roles Created:
1. **admin_user** - Full privileges
2. **regular_user** - Limited CRUD operations
3. **readonly_user** - SELECT only

### Privileges:
```sql
-- Admin User
GRANT ALL PRIVILEGES ON lostandfounddb.* TO 'admin_user'@'localhost';

-- Regular User
GRANT SELECT, INSERT, UPDATE ON lostandfounddb.User TO 'regular_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON lostandfounddb.Found_Item TO 'regular_user'@'localhost';
GRANT SELECT, INSERT, UPDATE ON lostandfounddb.Lost_Item TO 'regular_user'@'localhost';
GRANT SELECT, INSERT ON lostandfounddb.Claim TO 'regular_user'@'localhost';

-- Read-Only User
GRANT SELECT ON lostandfounddb.* TO 'readonly_user'@'localhost';
```

**GUI**: Implemented in `/admin/users` page

---

## 5. TRIGGERS (With GUI)

### Trigger 1: Auto-notify on Found Item Match
```sql
DELIMITER $$
CREATE TRIGGER notify_found_item_match
AFTER INSERT ON Found_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT Lost_By, 
           CONCAT('A found item matching "', NEW.Item_Name, '" was added!'),
           'Unread',
           NOW(),
           'Match'
    FROM Lost_Item
    WHERE Item_Name LIKE CONCAT('%', NEW.Item_Name, '%')
      AND Status = 'Active';
END$$
DELIMITER ;
```

### Trigger 2: Auto-update Claim on Status Change
```sql
DELIMITER $$
CREATE TRIGGER update_item_status_on_claim
AFTER UPDATE ON Claim
FOR EACH ROW
BEGIN
    IF NEW.Claim_Status = 'Approved' THEN
        UPDATE Found_Item 
        SET Status = 'Claimed' 
        WHERE Item_ID = NEW.Item_ID;
    END IF;
END$$
DELIMITER ;
```

### Trigger 3: Log Item Deletions
```sql
DELIMITER $$
CREATE TRIGGER log_item_deletion
BEFORE DELETE ON Found_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (OLD.Found_By, 
            CONCAT('Your found item "', OLD.Item_Name, '" was removed from the system'),
            'Unread',
            NOW(),
            'System');
END$$
DELIMITER ;
```

**GUI**: Implemented in `/admin/triggers` page

---

## 6. PROCEDURES & FUNCTIONS (With GUI)

### Procedure 1: Update Claim Status
```sql
DELIMITER $$
CREATE PROCEDURE UpdateClaimStatus(
    IN p_claim_id INT,
    IN p_status VARCHAR(20)
)
BEGIN
    UPDATE Claim 
    SET Claim_Status = p_status 
    WHERE Claim_ID = p_claim_id;
    
    -- Notify user
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT Claimed_By,
           CONCAT('Your claim #', p_claim_id, ' status: ', p_status),
           'Unread',
           NOW(),
           'Claim'
    FROM Claim
    WHERE Claim_ID = p_claim_id;
END$$
DELIMITER ;
```

### Function 1: Calculate Days Since Found
```sql
DELIMITER $$
CREATE FUNCTION DaysPassed(found_date DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN DATEDIFF(CURDATE(), found_date);
END$$
DELIMITER ;
```

### Function 2: Get User's Total Found Items
```sql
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
```

### Procedure 2: Archive Old Items
```sql
DELIMITER $$
CREATE PROCEDURE ArchiveOldItems(IN days_threshold INT)
BEGIN
    UPDATE Found_Item
    SET Status = 'Archived'
    WHERE DATEDIFF(CURDATE(), Found_Date) > days_threshold
      AND Status = 'Available';
END$$
DELIMITER ;
```

**GUI**: Implemented in `/admin/procedures` page

---

## 7. QUERIES (Application Logic with GUI)

### A. Nested Query: Find Users Who Claimed Items They Found
```sql
SELECT U.User_ID, U.First_Name, U.Email
FROM User U
WHERE U.User_ID IN (
    SELECT C.Claimed_By
    FROM Claim C
    WHERE C.Item_ID IN (
        SELECT F.Item_ID
        FROM Found_Item F
        WHERE F.Found_By = U.User_ID
    )
);
```
**GUI**: `/queries` page with "Nested Query" section

### B. Join Query: Get All Claims with User and Item Details
```sql
SELECT 
    C.Claim_ID,
    U.First_Name AS Claimant_Name,
    U.Email AS Claimant_Email,
    F.Item_Name,
    F.Description,
    L.Building_Name,
    L.Room_Number,
    C.Claim_Status,
    C.Claim_Date
FROM Claim C
JOIN User U ON C.Claimed_By = U.User_ID
JOIN Found_Item F ON C.Item_ID = F.Item_ID
JOIN Location L ON F.Location_ID = L.Location_ID
ORDER BY C.Claim_Date DESC;
```
**GUI**: `/queries` page with "Join Query" section

### C. Aggregate Query: Statistics Dashboard
```sql
SELECT 
    (SELECT COUNT(*) FROM Found_Item WHERE Status = 'Available') AS Total_Found_Items,
    (SELECT COUNT(*) FROM Lost_Item WHERE Status = 'Active') AS Total_Lost_Items,
    (SELECT COUNT(*) FROM Claim WHERE Claim_Status = 'Pending') AS Pending_Claims,
    (SELECT AVG(DATEDIFF(CURDATE(), Found_Date)) FROM Found_Item) AS Avg_Days_Unclaimed,
    (SELECT Category_Name FROM Category WHERE Category_ID = (
        SELECT Category_ID FROM Found_Item GROUP BY Category_ID ORDER BY COUNT(*) DESC LIMIT 1
    )) AS Most_Common_Category;
```
**GUI**: `/admin` dashboard with statistics cards

---

## 8. CRUD OPERATIONS (All with GUI)

### CREATE Operations:
- ✓ Add User (Register page)
- ✓ Add Found Item (Found Items page)
- ✓ Add Lost Item (Lost Items page)
- ✓ Add Claim (Claims page)
- ✓ Add Notification (Auto via triggers)
- ✓ Add Location (Admin page)
- ✓ Add Category (Admin page)

### READ Operations:
- ✓ View all Found Items with filters
- ✓ View all Lost Items with search
- ✓ View all Claims with status
- ✓ View Notifications
- ✓ View User profiles
- ✓ View Statistics (aggregate queries)

### UPDATE Operations:
- ✓ Update Claim Status (Admin/User)
- ✓ Update User Profile
- ✓ Mark Notification as Read
- ✓ Update Item Status
- ✓ Update User Privileges (Admin)

### DELETE Operations:
- ✓ Delete Found Item
- ✓ Delete Lost Item
- ✓ Delete Claim
- ✓ Delete User (Admin only)

---

## 9. TECHNICAL STACK

### Backend:
- Node.js + Express
- MySQL2 for database connection
- bcryptjs for password hashing
- JWT for authentication

### Frontend:
- React.js
- React Router for navigation
- Bootstrap for styling
- Axios for API calls

### Database:
- MySQL 8.0+
- InnoDB storage engine
- Foreign key constraints enabled

---

## 10. EVALUATION CHECKLIST

| Requirement | Status | Implementation |
|-------------|--------|----------------|
| ER Diagram (4-5 Entities) | ✅ | 9 entities designed |
| Relational Schema | ✅ | Correct mapping in schema.sql |
| Normal Form (3NF) | ✅ | All tables normalized |
| Users/Privileges with GUI | ✅ | /admin/users page |
| Triggers with GUI | ✅ | /admin/triggers page |
| Procedures/Functions with GUI | ✅ | /admin/procedures page |
| Create Operations | ✅ | All tables have create forms |
| Read Operations with GUI | ✅ | All entities have view pages |
| Update Operations with GUI | ✅ | Edit forms implemented |
| Delete Operations with GUI | ✅ | Delete buttons with confirmation |
| Nested Query with GUI | ✅ | /queries page |
| Join Query with GUI | ✅ | /queries page |
| Aggregate Query with GUI | ✅ | /admin dashboard |

---

## 11. SETUP INSTRUCTIONS

### Database Setup:
```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/triggers.sql
mysql -u root -p < database/procedures.sql
mysql -u root -p < database/sample_data.sql
```

### Backend Setup:
```bash
cd lostfound-backend
npm install
npm start
```

### Frontend Setup:
```bash
cd lostfound-frontend
npm install
npm start
```

---

## 12. DEMO CREDENTIALS

### Admin Account:
- Email: admin@university.edu
- Password: admin123

### User Account:
- Email: student@university.edu
- Password: student123

---

**Project Completed:** November 2025
**Database:** lostandfounddb
**Port:** Backend: 8800, Frontend: 3000
