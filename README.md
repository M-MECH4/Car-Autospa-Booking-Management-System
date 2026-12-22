# X-Pert Detailing (MUSTANG) — Car AutoSpa Booking Management System

A web-based Car AutoSpa Booking & Operations Management System built for **X-Pert Detailing** (Merlimau, Melaka) using **Jakarta Servlet**, **JSP / JSTL**, **Oracle Database**, and an external **Spring Boot OTP Microservice** for password recovery.

---

## ✨ Key Features

### Role-Based Portals
- **Customer Portal (`customer/`)**
  - Account registration, authentication, profile editing, and password management
  - Vehicle registration and management (`custVehicle.jsp`)
  - Service package browsing (`viewPackage.jsp`) and online booking creation/tracking (`custBooking.jsp`, `listBooking.jsp`)
  - Invoice viewing (`custInvoice.jsp`)
- **Staff & Owner Portal (`staff_owner/`)**
  - Staff and Owner dashboards with operational booking summaries
  - Booking management (`staffBooking.jsp`), invoice processing (`staffInvoice.jsp`), and vehicle records (`staffVehicle.jsp`)
  - Service package management supporting **Routine** and **Festive** package types (`managePackage.jsp`)
  - Customer management (`manageCustomer.jsp`) and Owner-only staff administration (`manageStaff.jsp`)
  - Operational reporting (`staffReport.jsp`)
- **OTP Password Recovery**
  - Integrates with the companion **MUSTANG OTP Microservice** (`OtpMicroserviceClient`) for email-based OTP generation and verification (`forgotPassword.jsp` → `verifyResetOtp.jsp` → `resetPassword.jsp`).

---

## 🛠️ Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **Backend** | Java 21, Jakarta Servlet / JSP, JSTL 3.0 (`jakarta.servlet.jsp.jstl-3.0.1.jar`) |
| **Runtime Server** | Apache Tomcat 10.1 |
| **Database** | Oracle Database (`ojdbc17.jar`, JDBC Thin Driver) |
| **Email / OTP Integration** | Jakarta Mail 2.0.1 + Companion Spring Boot OTP Service (`mustang-otp-service`) |
| **Frontend** | JSP, HTML5, CSS3 (`css/xpertTheme.css` + module stylesheets) |

---

## 📁 Project Structure

```text
MUSTANG/
├── database/
│   └── add_phone_number_constraints.sql    # Oracle CHECK constraints for numeric phone validation
└── src/main/
    ├── java/vehicleBooking/
    │   ├── ConnectionManager.java          # Oracle JDBC connection manager
    │   ├── bean/                           # BookingBean, CustomerBean, StaffBean, VehicleBean, PackageBean,
    │   │                                   # RoutineBean, FestivalBean, InvoiceBean, Dashboard*Bean
    │   ├── dao/                            # BookingDAO, CustDAO, StaffDAO, VehicleDAO, PackageDAO,
    │   │                                   # CustomerInvoiceDAO, StaffInvoiceDAO, ReportDAO, DashboardDAOs
    │   ├── servlet/                        # LoginController, RegisterController, BookingController,
    │   │   ├── customer/                   # Customer profile, vehicle & password controllers
    │   │   ├── staff/                      # Staff profile, vehicle & password controllers
    │   │   └── owner/                      # ManageStaffController, ReportController, OwnerpasswordController
    │   └── util/
    │       └── OtpMicroserviceClient.java  # HTTP client calling the MUSTANG OTP microservice
    └── webapp/
        ├── WEB-INF/lib/                    # ojdbc17, JSTL 3.0, Jakarta Mail & Activation JARs
        ├── css/                            # Theme and page-specific stylesheets
        ├── customer/                       # Customer dashboard, bookings, vehicles, packages & invoices
        ├── staff_owner/                    # Staff & Owner dashboards, management, packages & reports
        ├── login.jsp / register.jsp        # Authentication pages
        └── forgotPassword.jsp              # OTP password reset flow
```

---

## 🚀 Setup & Running Locally (Eclipse + Tomcat 10.1)

1. **Prerequisites**
   - **Java JDK 21**
   - **Apache Tomcat v10.1**
   - **Oracle Database** (configured for `jdbc:oracle:thin:@//localhost:1521/freepdb1`)
   - **Eclipse IDE for Enterprise Java and Web Developers**

2. **Configure Database Connection**
   - Ensure your Oracle database instance is running and the `MUSTANG` schema is loaded.
   - Optionally run `database/add_phone_number_constraints.sql` to enforce digits-only constraints on `CUSTOMER.CUSTPHONENUM` and `STAFF.STAFFPHONENUM`.
   - Update credentials in `src/main/java/vehicleBooking/ConnectionManager.java` if your Oracle host, service name (`freepdb1`), username, or password differs.

3. **Configure OTP Service (Optional for Password Reset)**
   - By default, `OtpMicroserviceClient.java` points to the hosted `mustang-otp-service` endpoint. Update `BASE_URL` if running [`mustang-otp-service`](https://github.com/M-MECH4/mustang-otp-service) locally.

4. **Import & Run in Eclipse**
   - **File** → **Import...** → **General** → **Existing Projects into Workspace** → select the `MUSTANG` directory.
   - Add **Apache Tomcat v10.1** under the **Servers** view, add the `MUSTANG` project to it, and start the server.
   - Open **`http://localhost:8080/MUSTANG/`** in your browser.

---

## 🔗 Related Repository

- Companion OTP Microservice: [M-MECH4/mustang-otp-service](https://github.com/M-MECH4/mustang-otp-service)
