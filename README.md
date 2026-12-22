# X-Pert Detailing (MUSTANG) — Car AutoSpa Booking Management System

![Java](https://img.shields.io/badge/Java-21-ED8B00?logo=openjdk&logoColor=white)
![Jakarta Servlet](https://img.shields.io/badge/Jakarta_Servlet-6.0_%2F_JSP-5382A1)
![Apache Tomcat](https://img.shields.io/badge/Apache_Tomcat-10.1-F8DC75?logo=apachetomcat&logoColor=black)
![Oracle Database](https://img.shields.io/badge/Oracle_DB-ojdbc17-F80000?logo=oracle&logoColor=white)

A role-based Car AutoSpa booking and workshop management web application built for **X-Pert Detailing** (Merlimau, Melaka) using Jakarta Servlet 6.0, JSP/JSTL 3.0, and Oracle Database, paired with an external Spring Boot OTP microservice for password recovery.

## Features

### Customer Portal (`customer/`)
- Account registration, session login, profile updates, and password changes.
- Vehicle registration, editing, and removal (`custVehicle.jsp`, `vehicleList.jsp`, `updateVehicleCust.jsp`).
- Service package browsing (`viewPackage.jsp`), booking creation, and booking history tracking (`custBooking.jsp`, `listBooking.jsp`).
- Customer invoice viewing (`custInvoice.jsp`).

### Staff & Owner Portal (`staff_owner/`)
- Separate Staff and Owner dashboards with active booking summaries (`staffDashboard.jsp`, `ownerDashboard.jsp`).
- Booking lifecycle handling (`staffBooking.jsp`), invoice management (`staffInvoice.jsp`), and vehicle records (`staffVehicle.jsp`).
- Service package catalog supporting **Routine** and **Festive** package types (`managePackage.jsp`).
- Customer administration (`manageCustomer.jsp`), Owner-only staff account management (`manageStaff.jsp`), and operational reports (`staffReport.jsp`).

### OTP Password Recovery
- Multi-step reset flow (`forgotPassword.jsp` -> `verifyResetOtp.jsp` -> `resetPassword.jsp`) backed by `OtpMicroserviceClient`, calling `/api/otp/create` and `/api/otp/verify` with optional `X-API-Key` header support.

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Backend** | Java 21, Jakarta Servlet 6.0, JSP, JSTL 3.0 (`jakarta.servlet.jsp.jstl-3.0.1.jar`) |
| **Application Server** | Apache Tomcat 10.1 |
| **Database** | Oracle Database (`ojdbc17.jar`, JDBC Thin Driver) |
| **Mail & OTP** | Jakarta Mail 2.0.1 (`MailConfig`) + Companion OTP Microservice (`OtpMicroserviceClient`) |
| **Frontend** | JSP, HTML5, CSS3 (`css/xpertTheme.css` and per-module stylesheets) |

## Project Structure

```text
Car-Autospa-Booking-Management-System/
├── database/
│   └── add_phone_number_constraints.sql    # Oracle CHECK constraints for digits-only phone columns
└── src/main/
    ├── java/vehicleBooking/
    │   ├── ConnectionManager.java          # Oracle JDBC connection helper (freepdb1 / MUSTANG)
    │   ├── bean/                           # Booking, Customer, Staff, Vehicle, Package, Routine, Festival, Invoice & Dashboard beans
    │   ├── dao/                            # JDBC DAOs for bookings, customers, staff, vehicles, packages, invoices & reports
    │   ├── servlet/                        # Auth, password reset (OTP), booking, package & customer controllers
    │   │   ├── customer/                   # ProfilecustController, custVehicleController, CustpasswordController
    │   │   ├── staff/                      # ProfileStaffController, StaffVehicleController, StaffpasswordController
    │   │   └── owner/                      # ManageStaffController, ReportController, OwnerpasswordController
    │   └── util/
    │       ├── MailConfig.java             # Loads mail/OTP settings from env vars or WEB-INF/mail.properties
    │       └── OtpMicroserviceClient.java  # HTTP client for /api/otp/create and /api/otp/verify
    └── webapp/
        ├── WEB-INF/
        │   ├── mail.properties.example     # Template for mail & OTP API key configuration
        │   └── lib/                        # ojdbc17, JSTL 3.0, Jakarta Mail & Activation JARs
        ├── css/                            # Shared theme and per-view stylesheets
        ├── customer/                       # Customer portal JSP views
        ├── staff_owner/                    # Staff and Owner portal JSP views
        └── *.jsp / index.html              # Landing, login, registration & OTP reset pages
```

## Configuration

### Database (`ConnectionManager.java`)
Default JDBC target: `jdbc:oracle:thin:@//localhost:1521/freepdb1` (`MUSTANG` schema). Update `DB_CONNECTION`, `DB_USER`, and `DB_PASSWORD` in `src/main/java/vehicleBooking/ConnectionManager.java` if your local Oracle instance differs.

Optionally run `database/add_phone_number_constraints.sql` to add `REGEXP_LIKE` numeric-only `CHECK` constraints on `CUSTOMER.CUSTPHONENUM` and `STAFF.STAFFPHONENUM`.

### Mail & OTP Credentials (`MailConfig.java`)
`MailConfig` reads credentials from environment variables first, then falls back to `src/main/webapp/WEB-INF/mail.properties` (copy from `mail.properties.example`):

| Environment Variable | Property Key | Purpose |
| :--- | :--- | :--- |
| `MUSTANG_MAIL_USERNAME` | `mail.username` | Sender Gmail address |
| `MUSTANG_MAIL_PASSWORD` | `mail.password` | 16-character Gmail App Password |
| `MUSTANG_OTP_API_KEY` | `otp.api.key` | Sent as `X-API-Key` to the OTP microservice |

By default, `OtpMicroserviceClient.java` targets `https://mustang-otp-service.vercel.app/api/otp`. Update `BASE_URL` if running [`mustang-otp-service`](https://github.com/M-MECH4/mustang-otp-service) locally (default port `8081`).

## Getting Started (Eclipse + Tomcat 10.1)

1. **Prerequisites:** Java JDK 21, Apache Tomcat 10.1, Oracle Database with the `MUSTANG` schema loaded, and Eclipse IDE for Enterprise Java and Web Developers.
2. **Import project:** In Eclipse, go to **File -> Import -> General -> Existing Projects into Workspace** and select the cloned repository directory.
3. **Configure server:** Add **Apache Tomcat v10.1** in the **Servers** view, assign the project to it, and start Tomcat.
4. **Open the app:** Visit `http://localhost:8080/MUSTANG/` (or the configured context root in `.settings/org.eclipse.wst.common.component`).

## Related Repository

- Companion OTP Microservice: [M-MECH4/mustang-otp-service](https://github.com/M-MECH4/mustang-otp-service)
