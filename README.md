<div align="center">

  <img src="assets/plastic-usage-banner.svg" alt="Plastic Usage Monitoring System" width="100%" />

  <h1>Plastic Usage Monitoring System</h1>
  <p><strong>Measure your footprint. Make mindful choices. Build a cleaner tomorrow.</strong></p>
  <p>A web application for recording plastic consumption, understanding usage patterns, and encouraging practical steps toward reducing everyday plastic waste.</p>
  <br/>

  <p>
    <img src="https://img.shields.io/badge/Java-11-2F6B4F?style=for-the-badge&logo=openjdk&logoColor=white" alt="Java 11" />
    <img src="https://img.shields.io/badge/Maven-Build-C49A54?style=for-the-badge&logo=apachemaven&logoColor=white" alt="Maven" />
    <img src="https://img.shields.io/badge/Apache_Tomcat-9-2F6B4F?style=for-the-badge&logo=apachetomcat&logoColor=white" alt="Tomcat 9" />
    <img src="https://img.shields.io/badge/License-Not_specified-lightgrey?style=for-the-badge" alt="License not specified" />
  </p>
  <p><a href="https://github.com/AmanShetty6/Plastic-Usage-Monitoring-System">Repository</a> · <a href="https://github.com/AmanShetty6/Plastic-Usage-Monitoring-System/issues">Report an issue</a></p>

</div>

---

<h2 align="center">♻️ The idea</h2>



Plastic is part of everyday life, but its cumulative impact is easy to overlook. This project turns that invisible habit into something people can record, review, and improve.

The **Plastic Usage Monitoring System** provides a central place for users to log plastic items, monitor usage against personal limits, view reports, and receive alerts. It also includes an administrator workspace for managing users and system-level information.

<h2 align="center">🌱 What you can do</h2>



<table>
  <tr>
    <td width="50%" valign="top"><h3>01 · Track daily usage</h3>Record bottles, bags, covers, and other plastic items, with quantities, dates, and usage details.</td>
    <td width="50%" valign="top"><h3>02 · Understand patterns</h3>Review usage summaries, trends, and reports to see how consumption changes over time.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><h3>03 · Stay aware</h3>Receive alerts when usage reaches or exceeds configured thresholds and keep track of notifications.</td>
    <td width="50%" valign="top"><h3>04 · Manage the system</h3>Use administrator functions to manage users, plastic-item records, settings, and reports.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><h3>05 · Find ways to reduce</h3>View reduction suggestions and monitor progress toward more mindful usage.</td>
    <td width="50%" valign="top"><h3>06 · Keep records organised</h3>Store usage entries, item details, alerts, and related records in a structured database.</td>
  </tr>
</table>

<h2 align="center">🧩 Built with</h2>



| **Layer** | **Technologies** |
|:---|:---|
| Backend | Java 11, Java Servlets |
| Web interface | JSP, HTML5, CSS3, JavaScript, JSTL |
| Database access | JDBC, HikariCP |
| Database engines | H2 (embedded fallback), MySQL connector |
| Build | Apache Maven |
| Runtime | Apache Tomcat 9 |
| Supporting libraries | Gson, jBCrypt, SLF4J, Logback |

<h2 align="center">⚙️ How the application is organised</h2>



```text
Browser
   │
   ▼
JSP views + HTML / CSS / JavaScript
   │
   ▼
Servlet controllers
   │
   ├── Authentication filters
   │
   ▼
Service layer
   │
   ▼
DAO layer
   │
   ▼
HikariCP + JDBC
   │
   ▼
H2 / MySQL database
```

The codebase is organised by responsibility:

```text
src/
└── main/
    ├── java/com/plastic/
    │   ├── dao/          # Database operations
    │   ├── database/     # Database connection and schema setup
    │   ├── filter/       # Request and authentication filters
    │   ├── listener/     # Application lifecycle
    │   ├── model/        # Application data models
    │   ├── service/      # Business logic
    │   ├── servlet/      # HTTP request controllers
    │   └── utils/        # Utility classes
    └── webapp/
        ├── WEB-INF/
        │   └── views/    # JSP application pages
        └── images/       # Application visual assets
```

<h2 align="center">🚀 Run it locally</h2>



<h3>🛠️ Requirements</h3>



- Java JDK 11 or later
- Apache Maven
- Windows for the included `.bat` launcher
- A browser

<h3>⚡ Option A — Quick start (Windows)</h3>



1. Clone the repository:

   ```bash
   git clone https://github.com/AmanShetty6/Plastic-Usage-Monitoring-System.git
   cd Plastic-Usage-Monitoring-System
   ```

2. Run the launcher:

   ```powershell
   .\start-project.bat
   ```

3. When the server is ready, open:

   **http://localhost:8082/plastic-usage-monitoring/**

The launcher starts the application and opens the browser. The current local demo setup uses the embedded H2 fallback and initialises its schema through the application.

<h3>📦 Option B — Build with Maven</h3>



From the project root:

```bash
mvn clean package
```

The generated WAR file is:

```text
target/plastic-usage-monitoring.war
```

Deploy the WAR to a compatible Tomcat 9 installation, start the server, and open the application using the context path:

```text
/plastic-usage-monitoring/
```

> **Database note:** The application contains database initialisation logic and JDBC support for H2 and MySQL. The local demo launcher is configured for the embedded H2 fallback. Configure and verify your own database connection before using a separate MySQL instance. Never commit database files, credentials, or local environment settings.

<h2 align="center">🔐 Security-minded configuration</h2>



- Password hashing is implemented with jBCrypt.
- Authentication is handled through servlet sessions and filters.
- Database access uses prepared statements in the shared database helper.
- Database credentials are read from environment variables where configured.
- Local database files, logs, build output, and local configuration are excluded from version control.

Use your own credentials and a properly configured database for any deployment beyond a local demonstration. The sample application is an academic project, not a production security certification.

<h2 align="center">📌 Project status</h2>



This repository contains the current MCA project implementation. The Maven package build has been completed successfully in the development environment; automated tests were not run as part of that build.

<h2 align="center">🤝 Contributing</h2>



Suggestions and bug reports are welcome. Open an issue with clear steps to reproduce a problem or describe the improvement you would like to see.

<h2 align="center">🌍 A note on the goal</h2>



The point is not just to count plastic. It is to make everyday consumption visible enough that better choices become easier.

<div align="center">
  <br/>
  <strong>Small changes. Measurable habits. Less plastic.</strong>
  <sub>Built as an academic project with sustainability in mind.</sub>
</div>
