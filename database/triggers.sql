-- =====================================================
-- TRIGGERS FOR LOST AND FOUND DATABASE
-- Implemented with GUI in Admin Panel
-- =====================================================

USE lostandfounddb;

-- =====================================================
-- TRIGGER 1: Auto-notify users when found item matches lost item
-- =====================================================
DELIMITER $$
CREATE TRIGGER notify_found_item_match
AFTER INSERT ON Found_Item
FOR EACH ROW
BEGIN
    -- Notify users who reported similar lost items
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT 
        Lost_By, 
        CONCAT('🔔 A found item matching "', NEW.Item_Name, '" was added on ', DATE_FORMAT(NEW.Found_Date, '%M %d, %Y')),
        'Unread',
        NOW(),
        'Match'
    FROM Lost_Item
    WHERE Item_Name LIKE CONCAT('%', NEW.Item_Name, '%')
      AND Status = 'Active'
      AND Category_ID = NEW.Category_ID;
END$$
DELIMITER ;

-- =====================================================
-- TRIGGER 2: Auto-update found item status when claim is approved
-- =====================================================
DELIMITER $$
CREATE TRIGGER update_item_status_on_claim
AFTER UPDATE ON Claim
FOR EACH ROW
BEGIN
    -- If claim is approved, mark item as claimed
    IF NEW.Claim_Status = 'Approved' AND OLD.Claim_Status != 'Approved' THEN
        UPDATE Found_Item 
        SET Status = 'Claimed' 
        WHERE Item_ID = NEW.Item_ID;
        
        -- Notify the user who found the item
        INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
        SELECT 
            Found_By,
            CONCAT('✅ The item "', Item_Name, '" you found has been claimed and approved'),
            'Unread',
            NOW(),
            'Claim'
        FROM Found_Item
        WHERE Item_ID = NEW.Item_ID;
    END IF;
    
    -- If claim is rejected, notify claimant
    IF NEW.Claim_Status = 'Rejected' AND OLD.Claim_Status != 'Rejected' THEN
        INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
        VALUES (
            NEW.Claimed_By,
            CONCAT('❌ Your claim #', NEW.Claim_ID, ' has been rejected'),
            'Unread',
            NOW(),
            'Claim'
        );
    END IF;
END$$
DELIMITER ;

-- =====================================================
-- TRIGGER 3: Log item deletions and notify finder
-- =====================================================
DELIMITER $$
CREATE TRIGGER log_found_item_deletion
BEFORE DELETE ON Found_Item
FOR EACH ROW
BEGIN
    -- Notify the user who found the item
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        OLD.Found_By, 
        CONCAT('🗑️ Your found item "', OLD.Item_Name, '" was removed from the system'),
        'Unread',
        NOW(),
        'System'
    );
END$$
DELIMITER ;

-- =====================================================
-- TRIGGER 4: Notify user when lost item is deleted
-- =====================================================
DELIMITER $$
CREATE TRIGGER log_lost_item_deletion
BEFORE DELETE ON Lost_Item
FOR EACH ROW
BEGIN
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        OLD.Lost_By,
        CONCAT('🗑️ Your lost item report for "', OLD.Item_Name, '" has been removed'),
        'Unread',
        NOW(),
        'System'
    );
END$$
DELIMITER ;

-- =====================================================
-- TRIGGER 5: Auto-notify when new claim is made
-- =====================================================
DELIMITER $$
CREATE TRIGGER notify_new_claim
AFTER INSERT ON Claim
FOR EACH ROW
BEGIN
    -- Notify the person who found the item
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    SELECT 
        Found_By,
        CONCAT('📋 Someone claimed the item "', Item_Name, '" that you found'),
        'Unread',
        NOW(),
        'Claim'
    FROM Found_Item
    WHERE Item_ID = NEW.Item_ID;
    
    -- Notify the claimant
    INSERT INTO Notification (User_ID, Message, Status, Date_Time, Notification_Type)
    VALUES (
        NEW.Claimed_By,
        CONCAT('📋 Your claim #', NEW.Claim_ID, ' has been submitted and is under review'),
        'Unread',
        NOW(),
        'Claim'
    );
END$$
DELIMITER ;

-- =====================================================
-- TRIGGER 6: Archive old items automatically
-- =====================================================
DELIMITER $$
CREATE TRIGGER check_old_items
BEFORE UPDATE ON Found_Item
FOR EACH ROW
BEGIN
    -- If item is older than 4 years (1460 days), mark for donation
    IF DATEDIFF(CURDATE(), NEW.Found_Date) > 1460 AND NEW.Status = 'Available' THEN
        SET NEW.Status = 'Ready for Donation';
    END IF;
END$$
DELIMITER ;

-- =====================================================
-- END OF TRIGGERS
-- =====================================================

-- Display all triggers
SELECT 
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'lostandfounddb'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING;
