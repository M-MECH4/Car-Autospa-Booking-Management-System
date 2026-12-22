<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String custID = (String) session.getAttribute("custID");
    String custName = (String) session.getAttribute("custName");
    String role = (String) session.getAttribute("role");

    if (custID == null || role == null || !"customer".equalsIgnoreCase(role)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    if (custName == null || custName.trim().isEmpty()) {
        custName = "Customer";
    }

    String successMessage = (String) session.getAttribute("successMessage");
    String errorMessage = (String) session.getAttribute("errorMessage");

    String prevPlate = (String) session.getAttribute("prevPlate");
    String prevBrand = (String) session.getAttribute("prevBrand");
    String prevModel = (String) session.getAttribute("prevModel");
    String prevYear  = (String) session.getAttribute("prevYear");

    session.removeAttribute("successMessage");
    session.removeAttribute("errorMessage");
    session.removeAttribute("prevPlate");
    session.removeAttribute("prevBrand");
    session.removeAttribute("prevModel");
    session.removeAttribute("prevYear");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Vehicle | X-PERT Detailing</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

    <!-- CSS Halaman -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/custVehicle.css?v=<%= System.currentTimeMillis() %>">

    <!-- CSS Sidebar & Tema -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/sidebar.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/xpertTheme.css?v=<%= System.currentTimeMillis() %>">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/footer.css?v=<%= System.currentTimeMillis() %>">

    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
</head>

<body>

<div class="xp-layout">

    <jsp:include page="/sidebar.jsp" />
    <main class="xp-main-content">

        <div class="vehicle-top">
            <div>
                <h1>Add Vehicle</h1>
                <p>Register a vehicle before creating a detailing booking.</p>
            </div>

            <a href="${pageContext.request.contextPath}/custVehicleController?action=list" class="new-booking-btn" style="text-decoration:none;">
                <i class="fa-solid fa-list"></i>
                Vehicle List
            </a>
        </div>

        <div class="booking-table-card" style="max-width:650px; padding:28px;">

            <!-- KOTAK NOTIFIKASI ERROR / SUKSES -->
            <% if (successMessage != null && !successMessage.trim().isEmpty()) { %>
                <div class="message success">
                    <%= successMessage %>
                </div>
            <% } %>

            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="message error">
                    <%= errorMessage %>
                </div>
            <% } %>

            <form action="${pageContext.request.contextPath}/custVehicleController" method="post">
                <input type="hidden" name="action" value="insert">

                <div class="form-group">
                    <label>Plate Number</label>
                    <input type="text" 
                           class="form-control" 
                           name="vehicleplatenum" 
                           placeholder="Example: ABC1234" 
                           value="<%= prevPlate != null ? prevPlate : "" %>" 
                           required>
                </div>

                <div class="form-group">
                    <label>Brand</label>
                    <input type="text" 
                           class="form-control" 
                           name="vehiclebrand" 
                           placeholder="Example: Perodua" 
                           value="<%= prevBrand != null ? prevBrand : "" %>" 
                           required>
                </div>

                <div class="form-group">
                    <label>Model</label>
                    <input type="text" 
                           class="form-control" 
                           name="vehiclemodel" 
                           placeholder="Example: Myvi" 
                           value="<%= prevModel != null ? prevModel : "" %>" 
                           required>
                </div>

                <div class="form-group">
                    <label>Year</label>
                    <input type="number"
                           class="form-control"
                           name="vehicleyear"
                           min="1901"
                           max="9999"
                           placeholder="Example: 2020"
                           value="<%= prevYear != null ? prevYear : "" %>"
                           required>
                </div>

                <button type="submit" class="submit-btn">
                    Add Vehicle
                </button>
            </form>
        </div>

    </main>

</div>

<footer id="footer">
    <div class="container">
      <div class="footer-grid">
        <div>
          <div class="footer-brand">X<span>-</span>PERT DETAILING</div>
          <p class="footer-tagline">Premium car detailing and maintenance services</p>
        </div>
        <div class="footer-col">
          <h3>Services</h3>
          <ul>
            <li><button type="button">Car Detailing</button></li>
            <li><button type="button">Ceramic Coating</button></li>
            <li><button type="button">Paint Protection</button></li>
            <li><button type="button">Interior Cleaning</button></li>
          </ul>
        </div>
        <div class="footer-col">
          <h3>Quick Links</h3>
          <ul>
            <li><button type="button">About Us</button></li>
            <li><button type="button">Book Now</button></li>
            <li><button type="button">Contact</button></li>
            <li><button type="button">FAQ</button></li>
          </ul>
        </div>
        <div class="footer-col">
          <h3>Contact</h3>
          <div class="footer-contact-item">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z" />
              <polyline points="22,6 12,13 2,6" />
            </svg>
            <a href="mailto:info@xpertdetailing.com">info@xpertdetailing.com</a>
          </div>
          <div class="footer-contact-item">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07A19.5 19.5 0 0 1 4.69 12a19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 3.6 1.17H6.6a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L7.91 8.7a16 16 0 0 0 6 6l.91-.91a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z" />
            </svg>
            <a href="tel:+60123456789">+60 12-345 6789</a>
          </div>
          <div class="footer-contact-item">
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" />
              <circle cx="12" cy="10" r="3" />
            </svg>
            <span>JC111, Jalan BMU 2,<br>Bandar Baru Merlimau Utara,<br>77300 Merlimau, Melaka</span>
          </div>
        </div>
      </div>
      <div class="footer-bottom">
        <p>&copy; 2026 X-PERT DETAILING. All rights reserved.</p>
      </div>
    </div>
</footer>

</body>
</html>