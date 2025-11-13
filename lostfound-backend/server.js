import express from "express";
import cors from "cors";
import { db } from "./db.js";

const app = express();
app.use(cors());
app.use(express.json());

app.get("/", (req, res) => res.send("✅ Lost & Found Backend Running"));

// ---------------- LOGIN ----------------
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

// ---------------- USER REGISTRATION ----------------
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

// ---------------- FOUND ITEMS CRUD ----------------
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

// ---------------- LOST ITEMS CRUD ----------------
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

// ---------------- CLAIMS ----------------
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

app.put("/claims/:id", (req, res) => {
  const { status } = req.body;
  db.query("CALL UpdateClaimStatus(?, ?)", [req.params.id, status], (err) =>
    err
      ? res.status(500).json(err)
      : res.send("✅ Claim status updated successfully")
  );
});

// ---------------- NOTIFICATIONS ----------------
app.get("/notifications", (req, res) => {
  db.query(
    "SELECT * FROM Notification ORDER BY Date_Time DESC",
    (err, result) => (err ? res.status(500).json(err) : res.json(result))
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

// ---------------- MARKETPLACE ----------------

// 1️⃣ Get items eligible for donation (older than 4 years)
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

// 2️⃣ Mark item for donation + create admin notification
app.put("/marketplace/donate/:id", (req, res) => {
  const { id } = req.params;

  // Step 1: Check if item exists
  db.query("SELECT * FROM Found_Item WHERE Item_ID = ?", [id], (err, result) => {
    if (err) {
      console.error("❌ Database error:", err);
      return res.status(500).json({ error: "Database error" });
    }
    if (result.length === 0) {
      return res.status(404).json({ error: "Item not found" });
    }

    // Step 2: Update item status
    const updateQuery = "UPDATE Found_Item SET Status = 'Donated' WHERE Item_ID = ?";
    db.query(updateQuery, [id], (updateErr) => {
      if (updateErr) {
        console.error("❌ Error updating donation status:", updateErr);
        return res.status(500).json({ error: "Error marking for donation" });
      }

      // Step 3: Create admin notification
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

// ---------------- SERVER ----------------
app.listen(8800, () =>
  console.log("🚀 Backend running on http://localhost:8800")
);