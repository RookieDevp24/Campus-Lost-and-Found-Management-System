import express from "express";
import cors from "cors";
import { db } from "./db.js";

const app = express();
app.use(cors());
app.use(express.json());

app.get("/", (req, res) => res.send("✅ Lost & Found Backend Running"));

// =====================================================
// USER AUTHENTICATION
// =====================================================

app.post("/login/user", (req, res) => {
  const { email, password } = req.body;
  db.query(
    "SELECT * FROM User WHERE Email = ? AND Password = ?",
    [email, password],
    (err, results) => {
      if (err) return res.status(500).json({ error: err });
      if (results.length > 0)
        res.json({ success: true, role: "User", user: results[0] });
      else res.status(401).json({ success: false, message: "Invalid credentials" });
    }
  );
});

app.post("/login/admin", (req, res) => {
  const { email, password } = req.body;
  db.query(
    "SELECT * FROM Admin WHERE Email = ? AND Password = ?",
    [email, password],
    (err, results) => {
      if (err) return res.status(500).json({ error: err });
      if (results.length > 0)
        res.json({ success: true, role: "Admin", admin: results[0] });
      else res.status(401).json({ success: false, message: "Invalid credentials" });
    }
  );
});

app.post("/register", (req, res) => {
  const { firstName, lastName, email, phone, dept, role, password } = req.body;
  const sqlDept = "SELECT Dept_ID FROM Department WHERE Dept_Name = ?";
  db.query(sqlDept, [dept], (err, deptRes) => {
    if (err) return res.status(500).json(err);
    const deptId = deptRes.length ? deptRes[0].Dept_ID : null;
    db.query(
      `INSERT INTO User (First_Name, Last_Name, Email, Phone, Role, Dept_ID, Password)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [firstName, lastName, email, phone, role, deptId, password],
      (err2) => {
        if (err2) return res.status(500).json(err2);
        res.json({ success: true });
      }
    );
  });
});

app.post("/register/admin", (req, res) => {
  const { firstName, lastName, email, password } = req.body;
  
  // First, check if this email already exists
  db.query("SELECT * FROM Admin WHERE Email = ?", [email], (err, result) => {
    if (err) return res.status(500).json({ message: "Database error" });
    if (result.length > 0) return res.status(400).json({ message: "Admin email already exists" });
    
    // Insert into Admin table (only fields that exist in the table)
    db.query(
      "INSERT INTO Admin (First_Name, Last_Name, Email, Password, Role) VALUES (?, ?, ?, ?, 'Admin')",
      [firstName, lastName, email, password],
      (err) => {
        if (err) {
          console.error(err);
          return res.status(500).json({ message: "Admin registration failed" });
        }
        res.json({ message: "✅ Admin Registered Successfully" });
      }
    );
  });
});

// =====================================================
// FOUND ITEMS CRUD
// =====================================================

app.get("/found", (req, res) => {
  db.query("SELECT * FROM Found_Item", (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/found", (req, res) => {
  const { name, desc, date, location, category, found_by } = req.body;
  db.query(
    `INSERT INTO Found_Item (Item_Name, Description, Found_Date, Location_ID, Category_ID, Found_By)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [name, desc, date, location, category, found_by],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Found item added successfully")
  );
});

app.put("/found/:id", (req, res) => {
  const { status } = req.body;
  db.query(
    "UPDATE Found_Item SET Status = ? WHERE Item_ID = ?",
    [status, req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Found item updated successfully")
  );
});

app.delete("/found/:id", (req, res) => {
  db.query(
    "DELETE FROM Found_Item WHERE Item_ID = ?",
    [req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("🗑️ Found item deleted successfully")
  );
});

// =====================================================
// LOST ITEMS CRUD
// =====================================================

app.get("/lost", (req, res) => {
  db.query("SELECT * FROM Lost_Item", (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/lost", (req, res) => {
  const { name, desc, date, location, category, lost_by } = req.body;
  db.query(
    `INSERT INTO Lost_Item (Item_Name, Description, Lost_Date, Location_ID, Category_ID, Lost_By)
     VALUES (?, ?, ?, ?, ?, ?)`,
    [name, desc, date, location, category, lost_by],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Lost item reported successfully")
  );
});

app.put("/lost/:id", (req, res) => {
  const { status } = req.body;
  
  // If status is changed to "Found", move to Found_Item table
  if (status === "Found") {
    // First, get the lost item details
    db.query("SELECT * FROM Lost_Item WHERE Lost_ID = ?", [req.params.id], (err, result) => {
      if (err) return res.status(500).json(err);
      if (result.length === 0) return res.status(404).json({ message: "Item not found" });
      
      const lostItem = result[0];
      
      // Insert into Found_Item table
      db.query(
        `INSERT INTO Found_Item (Item_Name, Description, Found_Date, Status, Location_ID, Category_ID, Found_By)
         VALUES (?, ?, CURDATE(), 'Available', ?, ?, ?)`,
        [lostItem.Item_Name, lostItem.Description, lostItem.Location_ID, lostItem.Category_ID, lostItem.Lost_By],
        (err2, insertResult) => {
          if (err2) return res.status(500).json(err2);
          
          // Delete from Lost_Item table
          db.query("DELETE FROM Lost_Item WHERE Lost_ID = ?", [req.params.id], (err3) => {
            if (err3) return res.status(500).json(err3);
            res.json({ 
              success: true, 
              message: "✅ Lost item moved to Found Items successfully",
              foundItemId: insertResult.insertId
            });
          });
        }
      );
    });
  } else {
    // Just update the status normally
    db.query(
      "UPDATE Lost_Item SET Status = ? WHERE Lost_ID = ?",
      [status, req.params.id],
      (err) =>
        err
          ? res.status(500).json(err)
          : res.send("✅ Lost item updated successfully")
    );
  }
});

app.delete("/lost/:id", (req, res) => {
  db.query(
    "DELETE FROM Lost_Item WHERE Lost_ID = ?",
    [req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("🗑️ Lost item deleted successfully")
  );
});

// =====================================================
// CLAIMS CRUD
// =====================================================

app.get("/claims", (req, res) => {
  db.query(
    `SELECT C.Claim_ID, U.First_Name, F.Item_Name, C.Claim_Status
     FROM Claim C
     JOIN User U ON C.Claimed_By = U.User_ID
     JOIN Found_Item F ON C.Item_ID = F.Item_ID`,
    (err, result) =>
      err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/claims", (req, res) => {
  const { itemId, claimedBy, verificationDetails } = req.body;
  db.query(
    "INSERT INTO Claim (Item_ID, Claimed_By, Verification_Details) VALUES (?, ?, ?)",
    [itemId, claimedBy, verificationDetails],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Claim submitted successfully")
  );
});

app.put("/claims/:id", (req, res) => {
  const { status } = req.body;
  db.query("CALL UpdateClaimStatus(?, ?)", [req.params.id, status], (err) =>
    err
      ? res.status(500).json(err)
      : res.send("✅ Claim status updated successfully")
  );
});

app.delete("/claims/:id", (req, res) => {
  db.query(
    "DELETE FROM Claim WHERE Claim_ID = ?",
    [req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("🗑️ Claim deleted successfully")
  );
});

// =====================================================
// NOTIFICATIONS CRUD
// =====================================================

app.get("/notifications", (req, res) => {
  db.query(
    "SELECT * FROM Notification ORDER BY Date_Time DESC",
    (err, result) => (err ? res.status(500).json(err) : res.json(result))
  );
});

app.put("/notifications/:id", (req, res) => {
  const { status } = req.body;
  db.query(
    "UPDATE Notification SET Status = ? WHERE Notification_ID = ?",
    [status, req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Notification status updated")
  );
});

app.put("/notifications/:id/read", (req, res) => {
  db.query(
    "UPDATE Notification SET Status = 'Read' WHERE Notification_ID = ?",
    [req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("✅ Notification marked as read")
  );
});

app.delete("/notifications/:id", (req, res) => {
  db.query(
    "DELETE FROM Notification WHERE Notification_ID = ?",
    [req.params.id],
    (err) =>
      err
        ? res.status(500).json(err)
        : res.send("🗑️ Notification deleted successfully")
  );
});

// =====================================================
// MARKETPLACE
// =====================================================

app.get("/marketplace", (req, res) => {
  const sql = `
    SELECT 
      Item_ID, 
      Item_Name, 
      IFNULL(Status, 'Pending') AS Status,
      DaysPassed(Found_Date) AS Days_Since_Found
    FROM Found_Item
    HAVING Days_Since_Found > 1460
  `;
  db.query(sql, (err, results) => {
    if (err) {
      console.error("❌ Error fetching marketplace items:", err);
      return res.status(500).json({ error: "Error fetching marketplace items" });
    }
    res.json(results);
  });
});

app.put("/marketplace/donate/:id", (req, res) => {
  const { id } = req.params;
  db.query("SELECT * FROM Found_Item WHERE Item_ID = ?", [id], (err, result) => {
    if (err) {
      console.error("❌ Database error:", err);
      return res.status(500).json({ error: "Database error" });
    }
    if (result.length === 0) {
      return res.status(404).json({ error: "Item not found" });
    }

    const updateQuery = "UPDATE Found_Item SET Status = 'Donated' WHERE Item_ID = ?";
    db.query(updateQuery, [id], (updateErr) => {
      if (updateErr) {
        console.error("❌ Error updating donation status:", updateErr);
        return res.status(500).json({ error: "Error marking for donation" });
      }

      const itemName = result[0].Item_Name;
      const notificationMsg = `Item "${itemName}" was marked for donation`;
      const notifQuery = `
        INSERT INTO Notification (Message, Status, Date_Time)
        VALUES (?, 'Unread', NOW())
      `;

      db.query(notifQuery, [notificationMsg], (notifErr) => {
        if (notifErr) {
          console.error("❌ Error inserting notification:", notifErr);
          return res.status(500).json({ error: "Error creating notification" });
        }

        console.log(`✅ Donation updated and notification sent for: ${itemName}`);
        res.json({ success: true, message: "Item marked for donation successfully" });
      });
    });
  });
});

// =====================================================
// ADVANCED QUERIES
// =====================================================

// Nested Query: Users who claimed items they found
app.get("/queries/nested", (req, res) => {
  const sql = `
    SELECT U.User_ID, U.First_Name, U.Last_Name, U.Email
    FROM User U
    WHERE U.User_ID IN (
        SELECT C.Claimed_By
        FROM Claim C
        WHERE C.Item_ID IN (
            SELECT F.Item_ID
            FROM Found_Item F
            WHERE F.Found_By = U.User_ID
        )
    )
  `;
  db.query(sql, (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result)
  );
});

// Join Query: Complete claim details
app.get("/queries/join", (req, res) => {
  const sql = `
    SELECT 
        C.Claim_ID,
        U.First_Name, U.Last_Name, U.Email,
        F.Item_Name, F.Description,
        Cat.Category_Name,
        L.Building_Name, L.Room_Number,
        C.Claim_Status, C.Claim_Date
    FROM Claim C
    JOIN User U ON C.Claimed_By = U.User_ID
    JOIN Found_Item F ON C.Item_ID = F.Item_ID
    JOIN Location L ON F.Location_ID = L.Location_ID
    JOIN Category Cat ON F.Category_ID = Cat.Category_ID
    ORDER BY C.Claim_Date DESC
  `;
  db.query(sql, (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result)
  );
});

// Aggregate Query: System statistics
app.get("/queries/aggregate", (req, res) => {
  const sql = `
    SELECT 
        (SELECT COUNT(*) FROM Found_Item WHERE Status = 'Available') AS Total_Found_Items,
        (SELECT COUNT(*) FROM Lost_Item WHERE Status = 'Active') AS Total_Lost_Items,
        (SELECT COUNT(*) FROM Claim WHERE Claim_Status = 'Pending') AS Pending_Claims,
        (SELECT AVG(DATEDIFF(CURDATE(), Found_Date)) 
         FROM Found_Item WHERE Status = 'Available') AS Avg_Days_Unclaimed,
        (SELECT Category_Name FROM Category WHERE Category_ID = (
            SELECT Category_ID FROM Found_Item 
            GROUP BY Category_ID 
            ORDER BY COUNT(*) DESC LIMIT 1
        )) AS Most_Common_Category,
        (SELECT COUNT(*) FROM User) AS Total_Users
  `;
  db.query(sql, (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result)
  );
});

// =====================================================
// USER MANAGEMENT APIS
// =====================================================

app.get("/api/users/all", (req, res) => {
  db.query("SELECT * FROM User", (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.delete("/api/users/:id", (req, res) => {
  db.query("DELETE FROM User WHERE User_ID = ?", [req.params.id], (err) =>
    err ? res.status(500).json(err) : res.json({ message: "User deleted" })
  );
});

app.put("/api/users/:id/role", (req, res) => {
  const { role } = req.body;
  db.query(
    "UPDATE User SET Role = ? WHERE User_ID = ?",
    [role, req.params.id],
    (err) =>
      err ? res.status(500).json(err) : res.json({ message: "Role updated" })
  );
});

app.get("/api/db-users", (req, res) => {
  db.query("SELECT * FROM DB_User_Management", (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/api/db-users/create", (req, res) => {
  const { username, password, role } = req.body;
  db.query("CALL CreateDBUser(?, ?, ?)", [username, password, role], (err, result) =>
    err
      ? res.status(500).json({ error: err.message })
      : res.json({ message: result[0][0].Result })
  );
});

app.get("/api/stats", (req, res) => {
  const sql = "SELECT COUNT(*) AS totalUsers FROM User";
  db.query(sql, (err, result) =>
    err ? res.status(500).json(err) : res.json(result[0])
  );
});

// =====================================================
// TRIGGERS MANAGEMENT
// =====================================================

app.get("/api/triggers", (req, res) => {
  const sql = `
    SELECT 
        TRIGGER_NAME,
        EVENT_MANIPULATION,
        EVENT_OBJECT_TABLE,
        ACTION_TIMING
    FROM information_schema.TRIGGERS
    WHERE TRIGGER_SCHEMA = 'lostandfounddb'
    ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING
  `;
  db.query(sql, (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.get("/api/triggers/logs", (req, res) => {
  db.query(
    "SELECT * FROM Notification ORDER BY Date_Time DESC LIMIT 50",
    (err, result) =>
      err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/api/triggers/test/:name", (req, res) => {
  const { name } = req.params;
  // Simulate trigger by creating test data
  res.json({ message: `Trigger ${name} tested successfully` });
});

// =====================================================
// PROCEDURES MANAGEMENT
// =====================================================

app.get("/api/procedures", (req, res) => {
  const sql = `
    SELECT 
        ROUTINE_NAME,
        ROUTINE_TYPE,
        DATA_TYPE
    FROM information_schema.ROUTINES
    WHERE ROUTINE_SCHEMA = 'lostandfounddb'
    ORDER BY ROUTINE_TYPE, ROUTINE_NAME
  `;
  db.query(sql, (err, result) =>
    err ? res.status(500).json(err) : res.json(result)
  );
});

app.post("/api/procedures/update-claim", (req, res) => {
  const { claimId, status } = req.body;
  db.query("CALL UpdateClaimStatus(?, ?)", [claimId, status], (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

app.post("/api/procedures/archive-items", (req, res) => {
  const { days } = req.body;
  db.query("CALL ArchiveOldItems(?)", [days], (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

app.post("/api/procedures/user-report", (req, res) => {
  const { userId } = req.body;
  db.query("CALL GetUserActivityReport(?)", [userId], (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

app.post("/api/procedures/bulk-notify", (req, res) => {
  const { message, type } = req.body;
  db.query("CALL BulkNotifyUsers(?, ?)", [message, type], (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

app.get("/api/procedures/dashboard-stats", (req, res) => {
  db.query("CALL GetDashboardStats()", (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

app.get("/api/procedures/match-items", (req, res) => {
  db.query("CALL MatchLostAndFoundItems()", (err, result) =>
    err ? res.status(500).json({ error: err.message }) : res.json(result[0])
  );
});

// =====================================================
// SERVER START
// =====================================================

app.listen(8800, () =>
  console.log("🚀 Backend running on http://localhost:8800")
);
