Database Introspector (Servlet/JSP)

A lightweight Java web application that connects to a user-provided database and generates a schema report with:

🗄️ Tables & Columns (types, PK/FK, defaults, nullable)

🔑 Primary / Foreign Keys

📊 Indexes

👀 Views

⚙️ Stored Procedures & Parameters

🔗 Table Relationships (FK graph)

📈 Optional Row Counts

Supports PostgreSQL, MySQL/MariaDB, SQL Server, and Oracle.

✨ Features

Web form for entering DB connection details

JDBC DatabaseMetaData introspection + vendor-specific fallbacks

Modern JSP report with logos & dark theme styling

Extensible (add JSON/CSV export, diagrams, etc.)

Runs on Tomcat 9+ (Servlet 4 API)

📂 Project Structure
db-introspector/
 ├─ src/main/java/com/example/dbinspector/   # Servlets & utilities
 ├─ src/main/webapp/                         # JSPs, styles, images
 │   ├─ index.jsp                            # Connection form (with logos)
 │   ├─ report.jsp                           # Full schema report (dark theme)
 │   └─ images/                              # Database logos (png/svg)
 ├─ pom.xml                                  # Maven config (WAR packaging)
 └─ README.md

⚙️ Setup & Run
1. Prerequisites

Java 11+

Maven 3.6+

Apache Tomcat 9.x (Servlet 4 API)

2. Clone & Build
git clone https://github.com/your-username/db-introspector.git
cd db-introspector
mvn clean package


This will generate:

target/db-introspector.war

3. Deploy to Tomcat

Copy the WAR into Tomcat’s webapps/ directory:

cp target/db-introspector.war /path/to/tomcat/webapps/


Start Tomcat, then open in your browser:

http://localhost:8080/db-introspector/

🖼️ Database Logos

Logos are displayed in the UI. Place these under src/main/webapp/images/:

mysql.png

postgresql.png

sqlserver.png

oracle.png

db-generic.png

🔒 Security Notes

Credentials are used only for the session, not persisted.

Use SSL/HTTPS in production.

Ensure connecting DB user has metadata privileges (information_schema, sys.*).

🚀 Extending

Add JSON/CSV export of schema metadata with Jackson

Integrate ER diagrams using D3.js or Cytoscape.js

Upgrade to Jakarta Servlet API for Tomcat 10+

📄 License

MIT License © 2025 Your Name
<img width="1015" height="811" alt="image" src="https://github.com/user-attachments/assets/9ab2e4b3-7c97-438a-96ff-b16d884104b9" />
<img width="1150" height="891" alt="image" src="https://github.com/user-attachments/assets/4507b155-da9d-4caf-929d-5a7ff34d8b2e" />

