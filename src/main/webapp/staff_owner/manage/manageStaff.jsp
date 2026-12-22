<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="vehicleBooking.bean.StaffBean" %>

<%!
    public String safe(String value) {
        if (value == null || value.trim().isEmpty()) return "-";
        return value;
    }

    public String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;")
                .replace("<", "&lt;")
                .replace(">", "&gt;");
    }

%>

<%
    String role = (String) session.getAttribute("role");
    String staffRole = (String) session.getAttribute("staffRole");

    if (role == null || role.trim().isEmpty()) {
        role = staffRole;
    }

    if (!"owner".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String ownerName = (String) session.getAttribute("name");
    if (ownerName == null || ownerName.trim().isEmpty()) {
        ownerName = (String) session.getAttribute("staffUsername");
    }
    if (ownerName == null || ownerName.trim().isEmpty()) {
        ownerName = "Owner";
    }

    ArrayList<StaffBean> staffList =
            (ArrayList<StaffBean>) request.getAttribute("staffList");

    if (staffList == null) {
        response.sendRedirect(request.getContextPath() + "/ManageStaffController");
        return;
    }

    String msg = request.getParameter("msg");
    String newStaffID = request.getParameter("newStaffID");

    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = request.getParameter("keyword");
    if (keyword == null) keyword = "";
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Manage Staff | X-PERT DETAILING</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/manageStaff.css?v=<%= System.currentTimeMillis() %>">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebar.css?v=<%= System.currentTimeMillis() %>">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/xpertTheme.css?v=<%= System.currentTimeMillis() %>">

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>
.password-requirements {
    grid-column: 1 / -1;
    background: #f9fbfe;
    padding: 16px 18px;
    border-radius: 14px;
    border: 1px solid #edf2f9;
    margin-top: 4px;
}

.password-requirements p {
    font-weight: 900;
    font-size: 13px;
    color: #2d4f5e;
    margin-bottom: 10px;
}

.requirements-list {
    display: flex;
    flex-wrap: wrap;
    gap: 10px 20px;
    list-style: none;
    padding-left: 0;
    margin: 0;
}

.requirements-list li {
    font-size: 12px;
    display: flex;
    align-items: center;
    gap: 8px;
    color: #5b6f8c;
    font-weight: 700;
}

.requirements-list li.valid {
    color: #2b7e3a;
}

.requirements-list .fa-circle-check {
    color: #2b7e3a;
}

.requirements-list .fa-circle-xmark {
    color: #c2412c;
}

.staff-password-wrapper {
    position: relative;
    display: flex;
    align-items: center;
}

.staff-password-wrapper .form-control {
    padding-right: 48px;
}

.staff-password-toggle {
    position: absolute;
    right: 10px;
    width: 34px;
    height: 34px;
    border: none;
    border-radius: 50%;
    background: transparent;
    color: #64748b;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    font-size: 15px;
}

.staff-password-toggle:hover {
    background: #f1f5f9;
    color: #074858;
}

.disabled-delete-btn {
    opacity: 0.45;
    cursor: not-allowed !important;
}

.row-inactive .view-btn,
.staff-table-card--inactive .view-btn {
    background-color: #475569 !important;
    background: #475569 !important;
    color: #ffffff !important;
    border: 1px solid #334155 !important;
    opacity: 1 !important;
    cursor: pointer !important;
    pointer-events: auto !important;
    box-shadow: 0 2px 6px rgba(15, 23, 42, 0.12) !important;
}

.row-inactive .view-btn:hover,
.staff-table-card--inactive .view-btn:hover {
    background-color: #334155 !important;
    background: #334155 !important;
    border-color: #1e293b !important;
    transform: translateY(-1px) !important;
    box-shadow: 0 4px 10px rgba(15, 23, 42, 0.20) !important;
}
</style>
</head>

<body>

<div class="xp-layout">

<jsp:include page="/sidebar.jsp" />

<main class="xp-main-content">

<div class="page-header">
    <div>
        <h1>
            <i class="fa-solid fa-users-gear" style="color:#074858; margin-right:10px;"></i>
            Manage Staff
        </h1>
        <p>Create, view, update and delete staff accounts. Staff with booking history will be kept as inactive.</p>
    </div>

    <button type="button" class="btn-open-form" onclick="toggleForm()">
      + Add Staff
    </button>
</div>

<% if ("success_create".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-success">
        <i class="fa-solid fa-circle-check"></i>
        Staff account registered successfully.
        <% if (newStaffID != null && !newStaffID.trim().isEmpty()) { %>
            Generated Staff ID: <strong><%= esc(newStaffID) %></strong>
        <% } %>
    </div>
<% } else if ("success_delete".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-success">
        <i class="fa-solid fa-trash-can"></i>
        Staff account deleted permanently.
    </div>
<% } else if ("success_soft_delete".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-info">
        <i class="fa-solid fa-circle-info"></i>
        Staff account is connected with booking history and has been deactivated as Inactive (soft deleted).
    </div>
<% } else if ("connectedData".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-lock"></i>
        This staff account is connected with booking data and has been kept as inactive.
    </div>
<% } else if ("existingEmail".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        This email address is already registered to another staff account. Please use a different email.
    </div>
<% } else if ("existingUsername".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        This username is already taken. Please choose a different username.
    </div>
<% } else if ("failed_create".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        Failed to register staff. Please check if the email or username is already registered and try again.
    </div>
<% } else if ("failed_delete".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        Failed to delete staff account.
    </div>
<% } else if ("empty".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Please fill in all fields.
    </div>
<% } else if ("invalidPhone".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Phone number must contain numbers only.
    </div>
<% } else if ("invalidPhoneLength".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Phone number must be 10 to 11 digits.
    </div>
<% } else if ("invalidEmail".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Please enter a valid email address with a domain (e.g., staff@gmail.com).
    </div>
<% } else if ("weakPassword".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Password must contain at least 8 characters, one uppercase letter, one lowercase letter, one number, and one special character (!@#$%^&*).
    </div>
<% } else if ("noOwner".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        Owner session not found. Please login again.
    </div>
<% } else if ("invalid".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-warning">
        <i class="fa-solid fa-triangle-exclamation"></i>
        Invalid staff ID.
    </div>
<% } else if ("success_update".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-success">
        <i class="fa-solid fa-pen-to-square"></i>
        Staff information updated successfully.
    </div>
<% } else if ("failed_update".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        Failed to update staff information.
    </div>
<% } else if ("error".equalsIgnoreCase(msg)) { %>
    <div class="alert alert-danger">
        <i class="fa-solid fa-circle-xmark"></i>
        An unexpected error occurred. Please check your inputs and try again.
    </div>
<% } %>

<%
    boolean keepStaffFormOpen = "existingEmail".equalsIgnoreCase(msg)
            || "existingUsername".equalsIgnoreCase(msg)
            || "failed_create".equalsIgnoreCase(msg)
            || "invalidEmail".equalsIgnoreCase(msg)
            || "invalidPhone".equalsIgnoreCase(msg)
            || "invalidPhoneLength".equalsIgnoreCase(msg)
            || "weakPassword".equalsIgnoreCase(msg)
            || "empty".equalsIgnoreCase(msg);
%>

<div class="form-card <%= keepStaffFormOpen ? "active" : "" %>" id="staffFormCard">
    <h2>
        <i class="fa-solid fa-user-plus" style="color:#074858; margin-right:8px;"></i>
        Register New Staff
    </h2>

    <form action="${pageContext.request.contextPath}/ManageStaffController"
          method="post"
          onsubmit="return validateStaffPasswordBeforeSubmit(event);">

        <input type="hidden" name="action" value="create">

        <div class="form-grid">

            <div class="form-group">
                <label>Full Name</label>
                <input type="text" name="staffName" class="form-control" placeholder="Enter full name" required>
            </div>

            <div class="form-group">
                <label>Username</label>
                <input type="text" name="staffUsername" class="form-control" placeholder="Enter username" required>
            </div>

            <div class="form-group">
                <label>Role <span class="badge-uneditable"><i class="fa-solid fa-lock"></i> Cannot be updated</span></label>
                <input type="text" value="Staff" class="form-control" readonly tabindex="-1">
            </div>

            <div class="form-group">
                <label>Email</label>
                <input type="email" name="staffEmail" id="createStaffEmail" class="form-control" placeholder="staff@gmail.com" required>
            </div>

            <div class="form-group">
                <label>Phone Number</label>
                <input type="text" name="staffPhoneNum" id="createStaffPhone" class="form-control" maxlength="11" placeholder="0123456789" required>
            </div>

            <div class="form-group">
                <label>Password</label>

                <div class="staff-password-wrapper">
                    <input type="password"
                           name="staffPassword"
                           id="staffPassword"
                           class="form-control"
                           placeholder="Password"
                           pattern="(?=.*[A-Z])(?=.*[a-z])(?=.*[0-9])(?=.*[!@#$%^&*]).{8,}"
                           title="Password must contain at least 8 characters, one uppercase letter, one lowercase letter, one number, and one special character (!@#$%^&*)."
                           required>

                    <button type="button"
                            class="staff-password-toggle"
                            onclick="toggleStaffPasswordVisibility()">
                        <i class="fa-regular fa-eye" id="staffPasswordEyeIcon"></i>
                    </button>
                </div>
            </div>

            <div class="password-requirements staff-password-rules">
                <p>
                    <i class="fa-solid fa-shield-halved"></i>
                    Password must contain:
                </p>

                <ul class="requirements-list">
                    <li id="staffReqLength">
                        <i class="fa-regular fa-circle-xmark"></i>
                        At least 8 characters
                    </li>
                    <li id="staffReqUpper">
                        <i class="fa-regular fa-circle-xmark"></i>
                        One uppercase letter
                    </li>
                    <li id="staffReqLower">
                        <i class="fa-regular fa-circle-xmark"></i>
                        One lowercase letter
                    </li>
                    <li id="staffReqNumber">
                        <i class="fa-regular fa-circle-xmark"></i>
                        One number
                    </li>
                    <li id="staffReqSpecial">
                        <i class="fa-regular fa-circle-xmark"></i>
                        One special character (!@#$%^&amp;*)
                    </li>
                </ul>
            </div>

        </div>

        <div class="form-actions">
            <button type="button" class="btn-cancel" onclick="toggleForm()">Cancel</button>

            <button type="submit" class="btn-save">
                <i class="fa-solid fa-check"></i>
                Register Staff
            </button>
        </div>
    </form>
</div>

<%
    ArrayList<StaffBean> activeStaffList = new ArrayList<StaffBean>();
    ArrayList<StaffBean> inactiveStaffList = new ArrayList<StaffBean>();
    if (staffList != null) {
        for (StaffBean s : staffList) {
            if (s.isActive()) {
                activeStaffList.add(s);
            } else {
                inactiveStaffList.add(s);
            }
        }
    }
%>

<div class="action-bar">
    <form class="search-form" action="${pageContext.request.contextPath}/ManageStaffController" method="get">
        <input type="text"
               name="keyword"
               class="search-input"
               placeholder="Search by ID, name, email, username, phone, role or status..."
               value="<%= esc(keyword) %>">

        <button type="submit" class="btn-search">
            <i class="fa-solid fa-magnifying-glass"></i>
            Search
        </button>
    </form>

    <div class="total-badge">
        <i class="fa-solid fa-users"></i>
        Total: <%= staffList == null ? 0 : staffList.size() %> staff (<%= activeStaffList.size() %> active, <%= inactiveStaffList.size() %> inactive)
    </div>
</div>

<!-- ================= ACTIVE STAFF SECTION ================= -->
<div class="staff-section">
    <div class="section-header-flex">
        <h2 class="section-title">
            <i class="fa-solid fa-circle-check"></i>
            Active Staff Accounts
        </h2>
        <span class="section-count-badge count-active">
            <i class="fa-solid fa-user-check"></i>
            <%= activeStaffList.size() %> Active
        </span>
    </div>

    <div class="package-divider"></div>

    <div class="staff-table-card">
        <table>
            <thead>
            <tr>
                <th>Staff ID</th>
                <th>Full Name</th>
                <th>Role</th>
                <th>Created by</th>
                <th>Action</th>
            </tr>
            </thead>
            <tbody>
            <%
                int rowNo = 0;
                if (activeStaffList.isEmpty()) {
            %>
            <tr>
                <td colspan="5" class="empty-row">No active staff records found.</td>
            </tr>
            <%
                } else {
                    for (StaffBean s : activeStaffList) {
                        rowNo++;
                        String deleteFormId = "deleteForm_" + rowNo;
                        boolean isOwnerStaff = "owner".equalsIgnoreCase(s.getStaffRole());

                        String creatorDisplay = "-";
                        if (!isOwnerStaff) {
                            if (s.getOwnerName() != null && !s.getOwnerName().trim().isEmpty()) {
                                creatorDisplay = s.getOwnerName().trim();
                            } else if (s.getOwnerID() != null && !s.getOwnerID().trim().isEmpty()) {
                                creatorDisplay = s.getOwnerID().trim();
                            }
                        }
            %>
            <tr>
                <td><span class="staff-id"><%= safe(s.getStaffID()) %></span></td>
                <td>
                    <div class="staff-name"><%= safe(s.getStaffName()) %></div>
                </td>
                <td>
                    <div class="role-status-badges">
                        <span class="role-pill <%= isOwnerStaff ? "role-owner" : "role-staff" %>"><%= safe(s.getStaffRole()).toUpperCase() %></span>
                        <span class="status-pill status-active">ACTIVE</span>
                    </div>
                </td>
                <td><%= esc(creatorDisplay) %></td>
                <td>
                    <div class="action-btns">
                        <button type="button"
                                class="view-btn"
                                data-staff-id="<%= esc(s.getStaffID()) %>"
                                data-staff-name="<%= esc(s.getStaffName()) %>"
                                data-staff-email="<%= esc(s.getStaffEmail()) %>"
                                data-staff-username="<%= esc(s.getStaffUsername()) %>"
                                data-staff-phone="<%= esc(s.getStaffPhoneNum()) %>"
                                data-staff-role="<%= esc(s.getStaffRole()) %>"
                                data-owner-id="<%= esc(s.getOwnerID()) %>"
                                data-owner-name="<%= esc(s.getOwnerName()) %>"
                                data-acc-status="<%= esc(s.getAccStatus()) %>"
                                onclick="openViewStaffModal(this)">
                            View
                        </button>

                        <% if (!isOwnerStaff) { %>
                            <button type="button"
                                    class="update-btn"
                                    data-staff-id="<%= esc(s.getStaffID()) %>"
                                    data-staff-name="<%= esc(s.getStaffName()) %>"
                                    data-staff-email="<%= esc(s.getStaffEmail()) %>"
                                    data-staff-username="<%= esc(s.getStaffUsername()) %>"
                                    data-staff-phone="<%= esc(s.getStaffPhoneNum()) %>"
                                    onclick="openUpdateStaffModal(this)">
                                Edit
                            </button>

                            <button type="button"
                                    class="delete-btn"
                                    data-form-id="<%= deleteFormId %>"
                                    data-staff-name="<%= esc(s.getStaffName()) %>"
                                    onclick="submitDeleteStaff(this)">
                                Delete
                            </button>

                            <form id="<%= deleteFormId %>"
                                  action="${pageContext.request.contextPath}/ManageStaffController"
                                  method="post"
                                  style="display:none;">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="staffID" value="<%= esc(s.getStaffID()) %>">
                            </form>
                        <% } %>
                    </div>
                </td>
            </tr>
            <%
                    }
                }
            %>
            </tbody>
        </table>
    </div>
</div>

<!-- ================= INACTIVE STAFF SECTION ================= -->
<div class="staff-section">
    <div class="section-header-flex">
        <h2 class="section-title unavailable-title">
            <i class="fa-solid fa-user-slash"></i>
            Inactive Staff Accounts
        </h2>
        <span class="section-count-badge count-inactive">
            <i class="fa-solid fa-lock"></i>
            <%= inactiveStaffList.size() %> Inactive
        </span>
    </div>

    <div class="package-divider"></div>

    <div class="staff-table-card staff-table-card--inactive">
        <table>
            <thead>
            <tr>
                <th>Staff ID</th>
                <th>Full Name</th>
                <th>Role</th>
                <th>Created by</th>
                <th>Action</th>
            </tr>
            </thead>
            <tbody>
            <%
                if (inactiveStaffList.isEmpty()) {
            %>
            <tr>
                <td colspan="5" class="empty-row">No inactive staff records.</td>
            </tr>
            <%
                } else {
                    for (StaffBean s : inactiveStaffList) {
                        rowNo++;
                        boolean isOwnerStaff = "owner".equalsIgnoreCase(s.getStaffRole());

                        String creatorDisplay = "-";
                        if (!isOwnerStaff) {
                            if (s.getOwnerName() != null && !s.getOwnerName().trim().isEmpty()) {
                                creatorDisplay = s.getOwnerName().trim();
                            } else if (s.getOwnerID() != null && !s.getOwnerID().trim().isEmpty()) {
                                creatorDisplay = s.getOwnerID().trim();
                            }
                        }
            %>
            <tr class="row-inactive">
                <td><span class="staff-id"><%= safe(s.getStaffID()) %></span></td>
                <td>
                    <div class="staff-name"><%= safe(s.getStaffName()) %></div>
                </td>
                <td>
                    <div class="role-status-badges">
                        <span class="role-pill <%= isOwnerStaff ? "role-owner" : "role-staff" %>"><%= safe(s.getStaffRole()).toUpperCase() %></span>
                        <span class="status-pill status-inactive">INACTIVE</span>
                    </div>
                </td>
                <td><%= esc(creatorDisplay) %></td>
                <td>
                    <div class="action-btns">
                        <button type="button"
                                class="view-btn"
                                data-staff-id="<%= esc(s.getStaffID()) %>"
                                data-staff-name="<%= esc(s.getStaffName()) %>"
                                data-staff-email="<%= esc(s.getStaffEmail()) %>"
                                data-staff-username="<%= esc(s.getStaffUsername()) %>"
                                data-staff-phone="<%= esc(s.getStaffPhoneNum()) %>"
                                data-staff-role="<%= esc(s.getStaffRole()) %>"
                                data-owner-id="<%= esc(s.getOwnerID()) %>"
                                data-owner-name="<%= esc(s.getOwnerName()) %>"
                                data-acc-status="<%= esc(s.getAccStatus()) %>"
                                onclick="openViewStaffModal(this)">
                            View
                        </button>

                        <% if (!isOwnerStaff) { %>
                            <button type="button"
                                    class="update-btn disabled-btn"
                                    disabled
                                    title="Deactivated accounts cannot be edited">
                                Edit
                            </button>

                            <button type="button"
                                    class="delete-btn disabled-btn"
                                    disabled
                                    title="Deactivated accounts cannot be deleted">
                                Delete
                            </button>
                        <% } %>
                    </div>
                </td>
            </tr>
            <%
                    }
                }
            %>
            </tbody>
        </table>
    </div>
</div>

</main>
</div>

<div class="modal" id="viewStaffModal">
    <div class="modal-box modal-box--view">

        <div class="modal-header">
            <h2>
                <i class="fa-solid fa-user-tie" style="color:#074858; margin-right:10px;"></i>
                Staff Details
            </h2>

            <button type="button" class="modal-close" onclick="closeViewStaffModal()">&times;</button>
        </div>

        <div class="modal-body">
            <div class="view-grid">

                <div class="view-field">
                    <span class="view-label">Staff ID</span>
                    <span class="view-value" id="viewStaffID">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Full Name</span>
                    <span class="view-value" id="viewStaffName">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Email</span>
                    <span class="view-value" id="viewStaffEmail">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Username</span>
                    <span class="view-value" id="viewStaffUsername">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Phone Number</span>
                    <span class="view-value" id="viewStaffPhone">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Role</span>
                    <span class="view-value" id="viewStaffRole">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Created by</span>
                    <span class="view-value" id="viewOwnerID">-</span>
                </div>

                <div class="view-field">
                    <span class="view-label">Status</span>
                    <span class="view-value" id="viewStaffStatus">-</span>
                </div>

            </div>
        </div>

        <div class="modal-footer">
            <button type="button" class="btn-cancel" onclick="closeViewStaffModal()">Close</button>
        </div>

    </div>
</div>

<div class="modal" id="updateStaffModal">
    <div class="modal-box modal-box--view">

        <div class="modal-header">
            <h2>
                <i class="fa-solid fa-pen-to-square" style="color:#074858; margin-right:10px;"></i>
                Update Staff
            </h2>

            <button type="button" class="modal-close" onclick="closeUpdateStaffModal()">&times;</button>
        </div>

        <form action="${pageContext.request.contextPath}/ManageStaffController" method="post" onsubmit="return validateUpdateStaff(event);">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="staffID" id="updateStaffID">

            <div class="modal-body">
                <div class="update-form-grid">

                    <div class="form-group">
                        <label>Full Name</label>
                        <input type="text" name="staffName" id="updateStaffName" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" name="staffEmail" id="updateStaffEmail" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Username</label>
                        <input type="text" name="staffUsername" id="updateStaffUsername" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label>Phone Number</label>
                        <input type="text" name="staffPhoneNum" id="updateStaffPhone" class="form-control" maxlength="11" required>
                    </div>

                </div>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn-cancel" onclick="closeUpdateStaffModal()">Cancel</button>

                <button type="submit" class="btn-save">
                    <i class="fa-solid fa-floppy-disk"></i>
                    Save Changes
                </button>
            </div>
        </form>

    </div>
</div>

<script>
function toggleForm() {
    document.getElementById("staffFormCard").classList.toggle("active");
}

function submitDeleteStaff(button) {
    const staffName = button.dataset.staffName || "this staff";
    const formId = button.dataset.formId;

    Swal.fire({
        title: "Delete Staff?",
        html:
            "<b>" + staffName + "</b><br><br>" +
            "Staff with booking history will be deactivated as Inactive (soft deleted), while staff without records will be permanently deleted.",
        icon: "warning",
        showCancelButton: true,
        confirmButtonColor: "#b91c1c",
        cancelButtonColor: "#6c757d",
        confirmButtonText: "Delete",
        cancelButtonText: "Cancel"
    }).then((result) => {
        if (result.isConfirmed) {
            document.getElementById(formId).submit();
        }
    });
}

function openViewStaffModal(button) {
    document.getElementById("viewStaffID").innerText = button.dataset.staffId || "-";
    document.getElementById("viewStaffName").innerText = button.dataset.staffName || "-";
    document.getElementById("viewStaffEmail").innerText = button.dataset.staffEmail || "-";
    document.getElementById("viewStaffUsername").innerText = button.dataset.staffUsername || "-";
    document.getElementById("viewStaffPhone").innerText = button.dataset.staffPhone || "-";
    document.getElementById("viewStaffRole").innerText = button.dataset.staffRole || "-";
    document.getElementById("viewOwnerID").innerText = button.dataset.ownerName || button.dataset.ownerId || "-";
    document.getElementById("viewStaffStatus").innerText = button.dataset.accStatus || "Active";

    document.getElementById("viewStaffModal").classList.add("active");
}

function closeViewStaffModal() {
    document.getElementById("viewStaffModal").classList.remove("active");
}

function openUpdateStaffModal(button) {
    document.getElementById("updateStaffID").value = button.dataset.staffId || "";
    document.getElementById("updateStaffName").value = button.dataset.staffName || "";
    document.getElementById("updateStaffEmail").value = button.dataset.staffEmail || "";
    document.getElementById("updateStaffUsername").value = button.dataset.staffUsername || "";
    document.getElementById("updateStaffPhone").value = button.dataset.staffPhone || "";

    document.getElementById("updateStaffModal").classList.add("active");
}

function closeUpdateStaffModal() {
    document.getElementById("updateStaffModal").classList.remove("active");
}

const staffPasswordInput = document.getElementById("staffPassword");
const staffReqLength = document.getElementById("staffReqLength");
const staffReqUpper = document.getElementById("staffReqUpper");
const staffReqLower = document.getElementById("staffReqLower");
const staffReqNumber = document.getElementById("staffReqNumber");
const staffReqSpecial = document.getElementById("staffReqSpecial");

function isStrongStaffPassword(password) {
    return /^(?=.*[A-Z])(?=.*[a-z])(?=.*[0-9])(?=.*[!@#$%^&*]).{8,}$/.test(password);
}

function updateStaffReq(element, valid, text) {
    if (!element) return;

    element.innerHTML = valid
        ? '<i class="fa-regular fa-circle-check"></i> ' + text
        : '<i class="fa-regular fa-circle-xmark"></i> ' + text;

    if (valid) {
        element.classList.add("valid");
    } else {
        element.classList.remove("valid");
    }
}

function refreshStaffPasswordRules() {
    if (!staffPasswordInput) return;

    const pwd = staffPasswordInput.value;

    updateStaffReq(staffReqLength, pwd.length >= 8, "At least 8 characters");
    updateStaffReq(staffReqUpper, /[A-Z]/.test(pwd), "One uppercase letter");
    updateStaffReq(staffReqLower, /[a-z]/.test(pwd), "One lowercase letter");
    updateStaffReq(staffReqNumber, /[0-9]/.test(pwd), "One number");
    updateStaffReq(staffReqSpecial, /[!@#$%^&*]/.test(pwd), "One special character (!@#$%^&*)");
}

function validateStaffPasswordBeforeSubmit(e) {
    const emailInput = document.getElementById("createStaffEmail") || document.querySelector("form[action*='ManageStaffController'] input[name='staffEmail']:not(#updateStaffEmail)");
    if (emailInput) {
        const emailVal = emailInput.value.trim();
        const emailRegex = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
        if (!emailRegex.test(emailVal)) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Email Address",
                text: "Please enter a valid email address with a domain (e.g. staff@gmail.com).",
                confirmButtonColor: "#074858"
            });
            emailInput.focus();
            return false;
        }
    }
    const phoneInput = document.getElementById("createStaffPhone") || document.querySelector("form[action*='ManageStaffController'] input[name='staffPhoneNum']:not(#updateStaffPhone)");
    if (phoneInput) {
        const phoneVal = phoneInput.value.trim();
        if (phoneVal === "" || !/^[0-9]+$/.test(phoneVal)) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Phone Number",
                text: "Phone number must contain numbers only.",
                confirmButtonColor: "#074858"
            });
            phoneInput.focus();
            return false;
        }
        if (phoneVal.length < 10 || phoneVal.length > 11) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Phone Number",
                text: "Phone number must be 10 to 11 digits.",
                confirmButtonColor: "#074858"
            });
            phoneInput.focus();
            return false;
        }
    }

    if (!staffPasswordInput) return true;

    const pwd = staffPasswordInput.value;

    refreshStaffPasswordRules();

    if (!isStrongStaffPassword(pwd)) {
        Swal.fire({
            icon: "warning",
            title: "Weak Password",
            text: "Password must contain at least 8 characters, one uppercase letter, one lowercase letter, one number, and one special character (!@#$%^&*).",
            confirmButtonColor: "#074858"
        });

        staffPasswordInput.focus();
        return false;
    }

    return true;
}

function validateUpdateStaff(e) {
    const emailInput = document.getElementById("updateStaffEmail");
    if (emailInput) {
        const emailVal = emailInput.value.trim();
        const emailRegex = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;
        if (!emailRegex.test(emailVal)) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Email Address",
                text: "Please enter a valid email address with a domain (e.g. staff@gmail.com).",
                confirmButtonColor: "#074858"
            });
            emailInput.focus();
            return false;
        }
    }
    const phoneInput = document.getElementById("updateStaffPhone");
    if (phoneInput) {
        const phoneVal = phoneInput.value.trim();
        if (phoneVal === "" || !/^[0-9]+$/.test(phoneVal)) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Phone Number",
                text: "Phone number must contain numbers only.",
                confirmButtonColor: "#074858"
            });
            phoneInput.focus();
            return false;
        }
        if (phoneVal.length < 10 || phoneVal.length > 11) {
            if (e && e.preventDefault) e.preventDefault();
            Swal.fire({
                icon: "warning",
                title: "Invalid Phone Number",
                text: "Phone number must be 10 to 11 digits.",
                confirmButtonColor: "#074858"
            });
            phoneInput.focus();
            return false;
        }
    }
    return true;
}

if (staffPasswordInput) {
    staffPasswordInput.addEventListener("input", refreshStaffPasswordRules);
    refreshStaffPasswordRules();
}

function toggleStaffPasswordVisibility() {
    const input = document.getElementById("staffPassword");
    const icon = document.getElementById("staffPasswordEyeIcon");

    if (!input || !icon) return;

    if (input.type === "password") {
        input.type = "text";

        // swapped: visible password shows closed eye
        icon.classList.remove("fa-eye-slash");
        icon.classList.add("fa-eye");
    } else {
        input.type = "password";

        // swapped: hidden password shows open eye
        icon.classList.remove("fa-eye");
        icon.classList.add("fa-eye-slash");
    }
}

<% if ("existingEmail".equalsIgnoreCase(msg)) { %>
document.addEventListener("DOMContentLoaded", function() {
    Swal.fire({
        icon: "error",
        title: "Email Already Registered",
        text: "This email address is already registered to another staff account. Please use a different email.",
        confirmButtonColor: "#074858"
    });
});
<% } else if ("existingUsername".equalsIgnoreCase(msg)) { %>
document.addEventListener("DOMContentLoaded", function() {
    Swal.fire({
        icon: "error",
        title: "Username Already Taken",
        text: "This username is already taken. Please choose a different username.",
        confirmButtonColor: "#074858"
    });
});
<% } %>
</script>

</body>
</html>