#!/bin/bash

# Lost and Found Database Setup Script
# Run this with: bash setup_database.sh

echo "================================================"
echo "Lost and Found Database Setup"
echo "================================================"
echo ""
echo "This will:"
echo "1. Create database and tables"
echo "2. Create triggers"
echo "3. Create procedures and functions"
echo "4. Load sample data"
echo ""
echo "You will be prompted for MySQL password 4 times"
echo ""
read -p "Press Enter to continue..."

echo ""
echo "Step 1/4: Creating database schema..."
mysql -u root -p < database/schema.sql

if [ $? -eq 0 ]; then
    echo "✅ Schema created successfully"
else
    echo "❌ Error creating schema"
    exit 1
fi

echo ""
echo "Step 2/4: Creating triggers..."
mysql -u root -p < database/triggers.sql

if [ $? -eq 0 ]; then
    echo "✅ Triggers created successfully"
else
    echo "❌ Error creating triggers"
    exit 1
fi

echo ""
echo "Step 3/4: Creating procedures and functions..."
mysql -u root -p < database/procedures.sql

if [ $? -eq 0 ]; then
    echo "✅ Procedures and functions created successfully"
else
    echo "❌ Error creating procedures"
    exit 1
fi

echo ""
echo "Step 4/4: Loading sample data..."
mysql -u root -p < database/sample_data.sql

if [ $? -eq 0 ]; then
    echo "✅ Sample data loaded successfully"
else
    echo "❌ Error loading sample data"
    exit 1
fi

echo ""
echo "================================================"
echo "✅ Database setup complete!"
echo "================================================"
echo ""
echo "To verify, run:"
echo "mysql -u root -p -e 'USE lostandfounddb; SHOW TABLES;'"
echo ""
