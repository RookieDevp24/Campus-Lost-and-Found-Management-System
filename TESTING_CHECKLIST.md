# 🧪 Testing Checklist - Lost and Found System

## ✅ Pre-Testing Setup

- [ ] MySQL server running
- [ ] Database `lostandfounddb` created with all tables
- [ ] Backend server running on port 8800
- [ ] Frontend server running on port 3001
- [ ] Browser opened to http://localhost:3001

---

## 🔐 Authentication Testing

### User Login
- [ ] Navigate to Login page
- [ ] Enter credentials: `john@example.com` / `password123`
- [ ] Click "Login as User"
- [ ] Verify redirect to User Dashboard
- [ ] Verify navbar shows "Logged in as: John"
- [ ] Verify "Logout" button appears

### Admin Login
- [ ] Logout from user account
- [ ] Click "Login"
- [ ] Enter credentials: `admin@pesu.edu` / `admin123`
- [ ] Click "Login as Admin"
- [ ] Verify redirect to Admin Dashboard
- [ ] Verify navbar shows "Admin Dashboard" link
- [ ] Verify admin-specific navigation items appear

### Session Persistence
- [ ] Login as user
- [ ] Refresh page (F5)
- [ ] Verify still logged in
- [ ] Verify user data persists

### Protected Routes
- [ ] Logout completely
- [ ] Try to access http://localhost:3001/found directly
- [ ] Verify redirect to login page
- [ ] Login and verify can access page

---

## 📦 Found Items - CRUD Testing

### CREATE (Add Found Item)
- [ ] Navigate to "Found Items" page
- [ ] Click "➕ Add Found Item" button
- [ ] Fill in form:
  - Item Name: "Test Laptop"
  - Description: "Black HP laptop"
  - Found Date: (select today)
  - Location ID: 1
  - Category ID: 1
- [ ] Click "Add Item"
- [ ] Verify success message: "✅ Found item added successfully!"
- [ ] Verify item appears in table immediately
- [ ] Verify modal closes automatically

### READ (View Found Items)
- [ ] Verify all found items display in table
- [ ] Check columns: ID, Item Name, Description, Status, Found Date, Actions
- [ ] Verify status badges show correct colors:
  - Green for "Available"
  - Blue for "Claimed"
  - Orange for "Donated"
- [ ] Verify dates format correctly

### UPDATE (Edit Item Status)
- [ ] Click "✏️ Edit" on any item
- [ ] Verify edit modal opens
- [ ] Change status to different value
- [ ] Click "Update Status"
- [ ] Verify success message appears
- [ ] Verify status badge updates in real-time
- [ ] Verify no page reload occurred

### DELETE (Remove Item)
- [ ] Click "🗑️ Delete" on the test item
- [ ] Verify confirmation dialog appears
- [ ] Click "Cancel" - verify item not deleted
- [ ] Click "🗑️ Delete" again
- [ ] Click "OK" on confirmation
- [ ] Verify success message
- [ ] Verify item removed from table immediately

### Real-Time Testing
- [ ] Add new item
- [ ] Verify it appears without manual refresh
- [ ] Edit an item status
- [ ] Verify table updates without reload
- [ ] Delete an item
- [ ] Verify immediate removal

---

## 🔍 Lost Items - CRUD Testing

### CREATE (Report Lost Item)
- [ ] Navigate to "Lost Items" page
- [ ] Click "➕ Report Lost Item" button
- [ ] Fill in form:
  - Item Name: "Test Wallet"
  - Description: "Brown leather wallet"
  - Lost Date: (select date)
  - Location ID: 2
  - Category ID: 2
- [ ] Click "Report Item"
- [ ] Verify success message
- [ ] Verify item appears in table

### READ (View Lost Items)
- [ ] Verify all lost items display
- [ ] Check status badges:
  - Red for "Lost"
  - Green for "Found"
  - Gray for "Resolved"
- [ ] Verify dates display correctly

### UPDATE (Change Status)
- [ ] Click "✏️ Edit" on lost item
- [ ] Change status from "Lost" to "Found"
- [ ] Submit form
- [ ] Verify status updates
- [ ] Verify badge color changes

### DELETE (Remove Report)
- [ ] Click "🗑️ Delete" on test item
- [ ] Confirm deletion
- [ ] Verify item removed immediately

---

## 📋 Claims - CRUD Testing

### CREATE (Submit Claim)
- [ ] Navigate to "Claims" page
- [ ] Click "➕ Submit Claim" button
- [ ] Select a found item from dropdown (only Available items should show)
- [ ] Enter proof of ownership: "This is my laptop, serial number XYZ123"
- [ ] Click "Submit Claim"
- [ ] Verify success message
- [ ] Verify claim appears in table with "Pending" status

### READ (View Claims)
- [ ] Verify all claims display
- [ ] Check columns: Claim ID, Claimed By, Item Name, Claim Status, Actions
- [ ] Verify status badges:
  - Yellow for "Pending"
  - Green for "Approved"
  - Red for "Rejected"

### UPDATE (Admin Status Update)
- [ ] Login as ADMIN
- [ ] Navigate to Claims page
- [ ] Verify "✏️ Update Status" button appears (admin only)
- [ ] Click "Update Status" on a pending claim
- [ ] Change status to "Approved"
- [ ] Click "Update Status (Uses Stored Procedure)"
- [ ] Verify success message
- [ ] Verify status updates
- [ ] **NOTE:** This uses the `UpdateClaimStatus` stored procedure

### DELETE (Remove Claim)
- [ ] Click "🗑️ Delete" on a claim
- [ ] Confirm deletion
- [ ] Verify claim removed from table

### Role-Based Access Testing
- [ ] Login as regular USER
- [ ] Navigate to Claims
- [ ] Verify "Update Status" button does NOT appear
- [ ] Verify only "Delete" button shows
- [ ] Login as ADMIN
- [ ] Verify "Update Status" button appears

---

## 🔔 Notifications - Update/Delete Testing

### READ (View Notifications)
- [ ] Navigate to "Notifications" page
- [ ] Verify all notifications display
- [ ] Check unread notifications have yellow background
- [ ] Verify "Unread" badge is yellow
- [ ] Verify "Read" badge is green

### UPDATE (Mark as Read - Individual)
- [ ] Find an "Unread" notification
- [ ] Click "✓ Mark Read" button
- [ ] Verify success message
- [ ] Verify status changes to "Read" immediately
- [ ] Verify badge color changes to green
- [ ] Verify yellow background removed
- [ ] Verify "Mark Read" button disappears for that notification

### UPDATE (Mark All as Read)
- [ ] Click "Mark All as Read" button (top right)
- [ ] Verify success message
- [ ] Verify ALL unread notifications become "Read"
- [ ] Verify all badges turn green
- [ ] Verify no yellow backgrounds remain

### DELETE (Remove Notification)
- [ ] Click "🗑️ Delete" on any notification
- [ ] Confirm deletion
- [ ] Verify success message
- [ ] Verify notification removed immediately

---

## 👥 Admin User Management Testing

### Prerequisites
- [ ] Login as ADMIN

### View Users
- [ ] Navigate to "Admin Dashboard" → "User Management"
- [ ] Verify all users display in table
- [ ] Check columns: User ID, Name, Email, Phone, Department, Role

### Update User Role
- [ ] Click "Change Role" on a user
- [ ] Select different role from dropdown
- [ ] Click "Update"
- [ ] Verify success message
- [ ] Verify role updates in table

### Delete User
- [ ] Click "Delete" on a user
- [ ] Confirm deletion
- [ ] Verify user removed from table
- [ ] **NOTE:** This will cascade delete related records

### Create Database User
- [ ] Click "Create DB User" button
- [ ] Enter username and password
- [ ] Click "Create User"
- [ ] Verify success message
- [ ] **NOTE:** This uses the `CreateDBUser` stored procedure

---

## ⚡ Trigger Management Testing

### Prerequisites
- [ ] Login as ADMIN

### View Triggers
- [ ] Navigate to "Admin Dashboard" → "Trigger Management"
- [ ] Verify 6 triggers display:
  1. notify_found_item_match
  2. update_item_status_on_claim
  3. log_found_item_deletion
  4. log_lost_item_deletion
  5. notify_new_claim
  6. check_old_items
- [ ] Verify details show for each trigger

### Test Trigger Functionality
- [ ] Test `notify_new_claim` trigger:
  - Go to Claims page
  - Submit a new claim
  - Go to Notifications page
  - Verify new notification was created automatically
- [ ] Test `update_item_status_on_claim` trigger:
  - Admin updates claim to "Approved"
  - Go to Found Items page
  - Verify item status changed to "Claimed"

---

## 📦 Procedures & Functions Testing

### Prerequisites
- [ ] Login as ADMIN

### View Procedures and Functions
- [ ] Navigate to "Admin Dashboard" → "Procedures & Functions"
- [ ] Verify 7 procedures display
- [ ] Verify 4 functions display

### Execute UpdateClaimStatus Procedure
- [ ] In Procedures section, find "UpdateClaimStatus"
- [ ] Enter Claim ID: (valid claim ID)
- [ ] Enter New Status: "Approved"
- [ ] Click "Execute"
- [ ] Verify success message
- [ ] Go to Claims page and verify status updated

### Execute GetDashboardStats Procedure
- [ ] Find "GetDashboardStats"
- [ ] Click "Execute" (no parameters needed)
- [ ] Verify statistics display:
  - Total Users
  - Total Found Items
  - Total Lost Items
  - Total Claims

### Test Functions
- [ ] Find "DaysPassed" function
- [ ] Enter a date
- [ ] Click "Execute"
- [ ] Verify days calculation result
- [ ] Test other functions similarly

---

## 🔎 Advanced Queries Testing

### Nested Queries
- [ ] Navigate to "Queries" page
- [ ] Click "Nested Queries" tab
- [ ] Click "Users with Most Found Items"
- [ ] Verify results display in table
- [ ] Click "Items Claimed by User ID"
- [ ] Enter user ID
- [ ] Verify results show
- [ ] Test "Categories with Most Lost Items"

### Join Queries
- [ ] Click "Join Queries" tab
- [ ] Click "Found Items with Location and Category"
- [ ] Verify results show joined data from multiple tables
- [ ] Test "Claims with User and Item Details"
- [ ] Verify user names and item names display correctly
- [ ] Test "User Activity Report"

### Aggregate Queries
- [ ] Click "Aggregate Queries" tab
- [ ] Click "Total Items per Category"
- [ ] Verify counts display correctly
- [ ] Click "Claims by Status"
- [ ] Verify Pending, Approved, Rejected counts
- [ ] Test "Items per Location"
- [ ] Test "User Contribution Stats"

---

## 🏪 Marketplace Testing

### View Old Items
- [ ] Navigate to "Marketplace" page
- [ ] Verify items older than 4 years display
- [ ] Check "Days Since Found" calculation

### Donate Item (if applicable)
- [ ] Click donate button on marketplace item
- [ ] Verify status changes to "Donated"

---

## 👤 User Dashboard Testing

### View Personal Stats
- [ ] Login as regular user
- [ ] Navigate to "User Dashboard"
- [ ] Verify personal statistics display:
  - Items found by user
  - Items reported lost
  - Claims submitted
  - Notifications received

---

## 🔄 Real-Time Features Testing

### Test All Real-Time Updates
- [ ] Open Found Items page
- [ ] Add new item - verify immediate appearance (no manual refresh)
- [ ] Edit item - verify instant update
- [ ] Delete item - verify instant removal
- [ ] Repeat for Lost Items, Claims, Notifications
- [ ] Verify success/error messages display correctly
- [ ] Verify loading states show during operations
- [ ] Verify form resets after successful submission

---

## 🎨 UI/UX Testing

### Visual Elements
- [ ] Verify all badges display correct colors
- [ ] Check buttons have proper icons
- [ ] Verify tables are responsive
- [ ] Check modals open and close properly
- [ ] Verify alerts auto-dismiss after 3 seconds
- [ ] Check loading spinners appear during async operations

### Navigation
- [ ] Verify navbar shows correct links based on role
- [ ] Test all navigation links work
- [ ] Verify active page highlights in navbar
- [ ] Check logout button works
- [ ] Verify user name displays in navbar

### Forms
- [ ] Test form validation (try submitting empty forms)
- [ ] Verify required fields marked
- [ ] Check date pickers work
- [ ] Test dropdowns populate correctly
- [ ] Verify forms reset after submission

---

## 🔒 Security Testing

### Protected Routes
- [ ] Logout completely
- [ ] Try accessing each page directly via URL
- [ ] Verify all redirect to login
- [ ] Try accessing admin pages as regular user
- [ ] Verify access denied or hidden

### Session Management
- [ ] Login and wait 30 minutes
- [ ] Try performing action
- [ ] Verify session handling (should still work with localStorage)
- [ ] Clear localStorage manually
- [ ] Verify logout behavior

---

## 🐛 Error Handling Testing

### Network Errors
- [ ] Stop backend server
- [ ] Try adding an item
- [ ] Verify error message displays
- [ ] Restart backend
- [ ] Verify operations resume normally

### Invalid Data
- [ ] Try entering invalid location ID (999)
- [ ] Verify error handling
- [ ] Try entering invalid date format
- [ ] Verify validation

### Database Errors
- [ ] Try deleting non-existent item
- [ ] Verify graceful error handling

---

## 📊 Final Checklist

### All Features Working
- [ ] Authentication (Login/Logout)
- [ ] Protected Routes
- [ ] Found Items CRUD
- [ ] Lost Items CRUD
- [ ] Claims CRUD
- [ ] Notifications Update/Delete
- [ ] User Management (Admin)
- [ ] Trigger Management (Admin)
- [ ] Procedures Execution (Admin)
- [ ] Nested Queries
- [ ] Join Queries
- [ ] Aggregate Queries
- [ ] Marketplace
- [ ] User Dashboard

### All Real-Time Operations
- [ ] Immediate updates after CREATE
- [ ] Instant changes after UPDATE
- [ ] Immediate removal after DELETE
- [ ] No manual page refresh needed
- [ ] Success messages display
- [ ] Error messages display

### All Admin Features
- [ ] Admin Dashboard access
- [ ] User Management
- [ ] Trigger Management
- [ ] Procedures & Functions
- [ ] Role-based access control
- [ ] Admin-only buttons visible

### Database Operations
- [ ] All triggers active
- [ ] All procedures executable
- [ ] All functions working
- [ ] Sample data loaded
- [ ] Foreign keys enforced
- [ ] Cascading deletes working

---

## 🎯 Success Criteria

**All items must be checked (✅) for complete testing.**

- **Total Test Cases:** 200+
- **Expected Pass Rate:** 100%
- **Critical Features:** All CRUD operations with real-time updates
- **Authentication:** Fully functional with protected routes
- **Admin Features:** All accessible and working
- **Database Operations:** All triggers, procedures, functions active

---

## 📝 Testing Notes

**Date Tested:** _______________
**Tester Name:** _______________
**Browser Used:** _______________
**Issues Found:** _______________

**Overall Status:** 
- [ ] ✅ All tests passed
- [ ] ⚠️ Minor issues found
- [ ] ❌ Major issues found

**Comments:**
_______________________________________________
_______________________________________________
_______________________________________________

---

**Testing Complete! 🎉**
