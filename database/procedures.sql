-- =====================================================
-- STORED PROCEDURES AND FUNCTIONS
-- Implemented with GUI in Admin Panel
-- =====================================================

USE lostandfounddb;

-- =====================================================
-- FUNCTION 1: Calculate days since item was found
-- =====================================================
DELIMITER $$
CREATE FUNCTION DaysPassed(found_date DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN DATEDIFF(CURDATE(), found_date);
END$$
DELIMITER ;

-- =====================================================
-- FUNCTION 2: Get total found items by user
-- =====================================================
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

-- =====================================================
-- FUNCTION 3: Get total lost items by user
-- =====================================================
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

-- =====================================================
-- FUNCTION 4: Calculate claim approval rate
-- =====================================================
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
-- PROCEDURE 1: Update claim status with notification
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
        CONCAT('Your claim #', p_claim_id, ' for "', v_item_name, '" is now: ', p_status),
        'Unread',
        NOW(),
        'Claim'
    );
    
    SELECT CONCAT('✅ Claim #', p_claim_id, ' updated to ', p_status) AS Result;
END$$
DELIMITER ;

-- =====================================================
-- PROCEDURE 2: Archive old items
-- =====================================================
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

-- =====================================================
-- PROCEDURE 3: Match lost and found items
-- =====================================================
DELIMITER $$
CREATE PROCEDURE MatchLostAndFoundItems()
BEGIN
    -- Create temporary table for matches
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
    
    -- Display matches
    SELECT * FROM item_matches;
    
    -- Clean up
    DROP TEMPORARY TABLE IF EXISTS item_matches;
END$$
DELIMITER ;

-- =====================================================
-- PROCEDURE 4: Generate user activity report
-- =====================================================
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

-- =====================================================
-- PROCEDURE 5: Bulk notify users
-- =====================================================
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

-- =====================================================
-- PROCEDURE 6: Get statistics dashboard
-- =====================================================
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

-- =====================================================
-- PROCEDURE 7: Create database user with privileges
-- =====================================================
DELIMITER $$
CREATE PROCEDURE CreateDBUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_role VARCHAR(30)
)
BEGIN
    DECLARE sql_stmt VARCHAR(500);
    
    -- Create the MySQL user
    SET @sql_create = CONCAT('CREATE USER IF NOT EXISTS ''', p_username, '''@''localhost'' IDENTIFIED BY ''', p_password, '''');
    PREPARE stmt FROM @sql_create;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
    
    -- Grant privileges based on role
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
    
    -- Log in management table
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
-- END OF PROCEDURES AND FUNCTIONS
-- =====================================================

-- Display all procedures
SELECT 
    ROUTINE_NAME,
    ROUTINE_TYPE,
    DATA_TYPE AS Return_Type
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'lostandfounddb'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;
