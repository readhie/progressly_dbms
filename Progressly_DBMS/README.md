# Progressly – DBMS Project

> *Track your journey. Showcase your growth. Connect with your future.*

## About the Project
**Progressly** is a student-focused growth and portfolio management platform designed to help students track their learning journey, showcase achievements, manage projects, and connect with future opportunities.

## Technologies Used
- **MySQL**
- **MySQL Workbench**
- **SQL**

## DBMS Concepts Implemented
- ER Diagram
- Normalization up to BCNF (including 1NF decomposition via `ProfileSocialLink`)
- Primary and Foreign Key Constraints
- `UNIQUE` and `CHECK` Constraints
- Joins and Subqueries
- Views
- Stored Procedures and Functions
- Triggers
- Cursors
- Exception Handling (`SIGNAL SQLSTATE` & `EXIT HANDLER`)

## Project Structure
```text
Progressly_DBMS/
│
├── README.md
│
├── SQL/
│   ├── Phase_1_Database_Creation.sql
│   ├── Phase_2_Table_Creation.sql
│   ├── Phase_3_Normalization.sql
│   ├── Phase_4_Procedures_Functions.sql
│   ├── Triggers.sql
│   ├── Cursors.sql
│   └── Progressly_Full_Database.sql
│
├── Documentation/
│   ├── Project_Report.pdf
│   └── DBMS_Concepts.pdf
│
├── ER_Diagram/
│   └── ER_Diagram.png
│
└── Screenshots/
    ├── Database_Tables.png
    ├── Stored_Procedures.png
    └── Triggers.png
```

## Database Details
- **Database Name:** `Progressly_Phase2DB` (Phase 2 initial schema) / `ProgresslyDB` (Normalized Phase 3 & 4 schema)
- **Full Export:** `SQL/Progressly_Full_Database.sql` (Self-contained dump ready to import in MySQL Workbench)

## How to Run / Import
1. Open **MySQL Workbench** and connect to your local MySQL server.
2. **To restore the complete database at once:**
   - Go to **Server → Data Import**.
   - Select **Import from Self-Contained File** and choose `SQL/Progressly_Full_Database.sql`.
   - Click **Start Import**.
3. **To run phase-by-phase scripts manually:**
   - Execute `SQL/Phase_1_Database_Creation.sql` through `SQL/Cursors.sql` sequentially in a SQL query tab.

## Project Objective
To design and implement a structured relational database that efficiently manages student profiles, projects, skills, achievements, learning activities, and connections while maintaining data integrity and reducing redundancy.
