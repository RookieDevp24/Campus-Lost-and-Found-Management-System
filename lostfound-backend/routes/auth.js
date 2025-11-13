import express from "express";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import { db } from "../db.js";

const router = express.Router();
const JWT_SECRET = "super_secret_key"; // change later if deploying

/* ---------------------------
   USER REGISTRATION
---------------------------- */
router.post("/register", async (req, res) => {
  try {
    const { first_name, last_name, email, phone, password, role, dept_id } = req.body;

    if (!email || !password || !first_name) {
      return res.status(400).json({ error: "Missing required fields" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const q = `INSERT INTO User (First_Name, Last_Name, Email, Phone, Password, Role, Dept_ID)
               VALUES (?, ?, ?, ?, ?, ?, ?)`;

    db.query(q, [first_name, last_name, email, phone, hashedPassword, role || "Student", dept_id || 1], (err, result) => {
      if (err) {
        console.error(err);
        return res.status(500).json({ error: "Database error" });
      }
      res.status(201).json({ message: "User registered successfully!" });
    });
  } catch (error) {
    res.status(500).json({ error: "Server error" });
  }
});

/* ---------------------------
   USER / ADMIN LOGIN
---------------------------- */
router.post("/login", (req, res) => {
  const { email, password } = req.body;
  if (!email || !password) return res.status(400).json({ error: "Email and password required" });

  // Try to find user in User table first
  const userQuery = "SELECT * FROM User WHERE Email = ?";
  db.query(userQuery, [email], async (err, results) => {
    if (err) return res.status(500).json({ error: "DB error" });

    if (results.length > 0) {
      const user = results[0];
      const valid = await bcrypt.compare(password, user.Password);
      if (!valid) return res.status(401).json({ error: "Invalid password" });

      const token = jwt.sign(
        { id: user.User_ID, email: user.Email, role: user.Role },
        JWT_SECRET,
        { expiresIn: "2h" }
      );
      return res.json({ message: "Login successful", token, role: user.Role });
    }

    // Try admin table next
    const adminQuery = "SELECT * FROM Admin WHERE Email = ?";
    db.query(adminQuery, [email], async (err2, results2) => {
      if (err2) return res.status(500).json({ error: "DB error" });

      if (results2.length === 0) return res.status(404).json({ error: "User not found" });

      const admin = results2[0];
      const valid = await bcrypt.compare(password, admin.Password);
      if (!valid) return res.status(401).json({ error: "Invalid password" });

      const token = jwt.sign(
        { id: admin.Admin_ID, email: admin.Email, role: "Admin" },
        JWT_SECRET,
        { expiresIn: "2h" }
      );
      return res.json({ message: "Admin login successful", token, role: "Admin" });
    });
  });
});

export default router;