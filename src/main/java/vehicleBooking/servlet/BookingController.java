package vehicleBooking.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Properties;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import vehicleBooking.bean.BookingBean;
import vehicleBooking.bean.PackageBean;
import vehicleBooking.dao.BookingDAO;
import vehicleBooking.dao.PackageDAO;
import vehicleBooking.util.MailConfig;

@WebServlet("/BookingController")
public class BookingController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final String CUSTOMER_BOOKING_LIST = "/customer/booking/listBooking.jsp";
    private static final String CUSTOMER_BOOKING_FORM = "/customer/booking/custBooking.jsp";
    private static final String STAFF_BOOKING_PAGE = "/staff_owner/booking/staffBooking.jsp";
    private static final ZoneId APP_ZONE = ZoneId.of("Asia/Kuala_Lumpur");

    public BookingController() {
        super();
        System.out.println("BOOKING CONTROLLER LOADED");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session != null && session.getAttribute("staffID") != null) {
            response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            return;
        }

        response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("BOOKING CONTROLLER POST RUNNING");

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");

        System.out.println("BOOKING ACTION = " + action);
        System.out.println("SESSION CUSTID = " + session.getAttribute("custID"));
        System.out.println("SESSION STAFFID = " + session.getAttribute("staffID"));
        System.out.println("SESSION ROLE = " + session.getAttribute("role"));

        try {
            if ("updateProgress".equalsIgnoreCase(action)
                    || "updateServiceProgress".equalsIgnoreCase(action)) {

                if (!isStaffOrOwner(session)) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp");
                    return;
                }

                updateProgress(request, response, session);
                return;
            }

            if ("sendNotification".equalsIgnoreCase(action)
                    || "send".equalsIgnoreCase(action)
                    || "notify".equalsIgnoreCase(action)) {

                if (!isStaffOrOwner(session)) {
                    response.sendRedirect(request.getContextPath() + "/login.jsp");
                    return;
                }

                sendNotification(request, response, session);
                return;
            }

            if (session.getAttribute("custID") == null) {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }

            if ("create".equalsIgnoreCase(action)) {
                createBooking(request, response, session);
                return;
            }

            if ("update".equalsIgnoreCase(action)) {
                updateBooking(request, response, session);
                return;
            }

            if ("delete".equalsIgnoreCase(action)) {
                deleteBooking(request, response, session);
                return;
            }

            session.setAttribute("errorMessage", "Invalid booking action.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);

        } catch (Exception e) {
            e.printStackTrace();

            if (isStaffOrOwner(session)) {
                session.setAttribute("errorMessage", "Error: " + e.getMessage());
                response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            } else {
                session.setAttribute("errorMessage", "Error: " + e.getMessage());
                response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            }
        }
    }

    // =========================
    // STAFF: UPDATE PROGRESS
    // =========================
    private void updateProgress(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws Exception {

        String bookingID = request.getParameter("bookingID");
        String bookingStatus = request.getParameter("bookingStatus");

        if (isEmpty(bookingStatus)) {
            bookingStatus = request.getParameter("status");
        }

        if (isEmpty(bookingStatus)) {
            bookingStatus = request.getParameter("serviceProgress");
        }

        System.out.println("========== UPDATE PROGRESS DEBUG ==========");
        System.out.println("BOOKING ID = " + bookingID);
        System.out.println("BOOKING STATUS = " + bookingStatus);
        System.out.println("===========================================");

        if (isEmpty(bookingID) || isEmpty(bookingStatus)) {
            session.setAttribute("errorMessage", "Please select booking and progress status.");
            response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            return;
        }

        BookingBean details = BookingDAO.getBookingDetailsForNotification(bookingID.trim());

        if (details == null) {
            session.setAttribute("errorMessage", "Booking not found.");
            response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            return;
        }

        String currentStatus = details.getBookingStatus() != null ? details.getBookingStatus().trim() : "";
        String newStatus = bookingStatus.trim();
        String statusUpper = newStatus.toUpperCase();

        if (currentStatus.equalsIgnoreCase(newStatus)) {
            session.setAttribute("successMessage",
                    "Service progress is already " + statusUpper + ". No changes were made, and no notification email was sent.");
            response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            return;
        }

        String staffID = (String) session.getAttribute("staffID");

        int row = BookingDAO.updateServiceProgress(
                bookingID.trim(),
                newStatus,
                staffID
        );

        if (row > 0) {
            String targetEmail = details.getCustEmail();
            String custName = details.getCustName();
            String plate = details.getVehiclePlateNum();
            String packageName = details.getPackageName();

            String notifMsg;
            if ("COMPLETED".equals(statusUpper)) {
                notifMsg = "Great news! The service for your vehicle ("
                        + (plate != null ? plate : "service")
                        + ") has been completed. Your vehicle is ready for collection.";
            } else if ("IN PROGRESS".equals(statusUpper)) {
                notifMsg = "Your vehicle ("
                        + (plate != null ? plate : "service")
                        + ") status has been updated to IN PROGRESS. Our specialists are currently attending to it.";
            } else {
                notifMsg = "Your vehicle ("
                        + (plate != null ? plate : "service")
                        + ") service progress has been updated to " + statusUpper + ".";
            }

            boolean emailSent = false;
            if (!isEmpty(targetEmail)) {
                emailSent = sendCustomerNotificationEmail(
                        targetEmail.trim(),
                        custName,
                        bookingID.trim(),
                        plate,
                        packageName,
                        statusUpper,
                        notifMsg
                );
            }

            if (emailSent) {
                session.setAttribute("successMessage",
                        "Service marked as " + statusUpper + " and notification email sent automatically to " + targetEmail + ".");
            } else if (!isEmpty(targetEmail)) {
                session.setAttribute("successMessage",
                        "Service marked as " + statusUpper + ". (Failed to deliver email to " + targetEmail + ").");
            } else {
                session.setAttribute("successMessage",
                        "Service marked as " + statusUpper + ". (No customer email found).");
            }
        } else {
            session.setAttribute("errorMessage", "Progress was not updated.");
        }

        response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
    }

    // =========================
    // STAFF: SEND NOTIFICATION
    // =========================
    private void sendNotification(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws Exception {

        String bookingID = request.getParameter("bookingID");
        String notificationMessage = request.getParameter("notificationMessage");

        if (isEmpty(notificationMessage)) {
            notificationMessage = request.getParameter("message");
        }

        if (isEmpty(notificationMessage)) {
            notificationMessage = "Your vehicle service progress has been updated. Please check your booking details.";
        }

        System.out.println("========== SEND NOTIFICATION DEBUG ==========");
        System.out.println("BOOKING ID = " + bookingID);
        System.out.println("MESSAGE = " + notificationMessage);
        System.out.println("=============================================");

        if (isEmpty(bookingID)) {
            session.setAttribute("errorMessage", "Invalid booking ID.");
            response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
            return;
        }

        BookingBean details = BookingDAO.getBookingDetailsForNotification(bookingID.trim());

        String targetEmail = request.getParameter("custEmail");
        if (isEmpty(targetEmail) && details != null) {
            targetEmail = details.getCustEmail();
        }

        String custName = details != null ? details.getCustName() : null;
        String plate = details != null ? details.getVehiclePlateNum() : null;
        String packageName = details != null ? details.getPackageName() : null;
        String bookingStatus = details != null ? details.getBookingStatus() : null;

        boolean emailSent = false;
        if (!isEmpty(targetEmail)) {
            emailSent = sendCustomerNotificationEmail(
                    targetEmail.trim(),
                    custName,
                    bookingID.trim(),
                    plate,
                    packageName,
                    bookingStatus,
                    notificationMessage.trim()
            );
        }

        int row = BookingDAO.sendNotification(bookingID.trim(), notificationMessage.trim());

        if (row > 0 && emailSent) {
            session.setAttribute("successMessage", "Notification email sent successfully to " + targetEmail + ".");
        } else if (row > 0) {
            session.setAttribute("successMessage", "Notification marked as sent. (No email address found or email delivery skipped)");
        } else {
            session.setAttribute("errorMessage", "Notification was not sent.");
        }

        response.sendRedirect(request.getContextPath() + STAFF_BOOKING_PAGE);
    }

    private boolean sendCustomerNotificationEmail(String toEmail, String custName, String bookingID,
                                                  String vehiclePlate, String packageName,
                                                  String bookingStatus, String customMessage) {
        if (toEmail == null || toEmail.trim().isEmpty()) {
            System.out.println("No customer email specified for booking " + bookingID);
            return false;
        }

        final String notifFromEmail = MailConfig.getFromEmail(getServletContext());
        final String notifAppPassword = MailConfig.getAppPassword(getServletContext());
        if (notifFromEmail.isEmpty() || notifAppPassword.isEmpty()) {
            System.err.println("Mail credentials not configured in WEB-INF/mail.properties or environment variables.");
            return false;
        }

        try {
            Properties props = new Properties();
            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");

            jakarta.mail.Session mailSession = jakarta.mail.Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(notifFromEmail, notifAppPassword);
                }
            });

            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(notifFromEmail));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            String emailSubject = "COMPLETED".equalsIgnoreCase(bookingStatus)
                    ? "MUSTANG Autospa - Vehicle Service Completed! [Booking #" + bookingID + "]"
                    : "MUSTANG Autospa - Vehicle Service Update [Booking #" + bookingID + "]";
            message.setSubject(emailSubject);

            String body =
                    "Hello " + (custName != null ? custName : "Valued Customer") + ",\n\n" +
                    "Here is an update regarding your vehicle booking with MUSTANG Autospa:\n\n" +
                    "--------------------------------------------------\n" +
                    "Booking ID      : " + bookingID + "\n" +
                    "Vehicle Plate   : " + (vehiclePlate != null ? vehiclePlate : "-") + "\n" +
                    "Service Package : " + (packageName != null ? packageName : "-") + "\n" +
                    "Current Status  : " + (bookingStatus != null ? bookingStatus : "UPDATED") + "\n" +
                    "--------------------------------------------------\n\n" +
                    "Status Message:\n" +
                    customMessage + "\n\n" +
                    "If you have any questions or need further assistance, please contact us.\n\n" +
                    "Thank you for choosing MUSTANG Autospa!\n" +
                    "MUSTANG Service Team";

            message.setText(body);
            Transport.send(message);

            System.out.println("Customer notification email sent successfully to " + toEmail);
            return true;
        } catch (Exception e) {
            System.err.println("Failed to send customer notification email: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // =========================
    // CUSTOMER: CREATE BOOKING
    // =========================
    private void createBooking(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws Exception {

        String custID = (String) session.getAttribute("custID");

        String bookingDate = request.getParameter("bookingDate");
        String bookingTime = request.getParameter("bookingTime");
        String packageID = request.getParameter("packageID");
        String vehiclePlateNum = request.getParameter("vehiclePlateNum");

        if (isEmpty(bookingDate) && isEmpty(bookingTime)) {
            session.setAttribute("errorMessage", "Please select a booking date and an available time slot.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (isEmpty(bookingDate)) {
            session.setAttribute("errorMessage", "Please select a booking date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (isEmpty(bookingTime)) {
            session.setAttribute("errorMessage", "Please select an available booking time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (isEmpty(packageID) || isEmpty(vehiclePlateNum)) {
            session.setAttribute("errorMessage", "Please select both a package and vehicle.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        bookingDate = bookingDate.trim();
        bookingTime = bookingTime.trim();
        packageID = packageID.trim();
        vehiclePlateNum = vehiclePlateNum.trim().toUpperCase();

        if (!isValidBookingDate(bookingDate)) {
            session.setAttribute("errorMessage", "Please select a valid booking date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (!isValidBookingTime(bookingTime)) {
            session.setAttribute("errorMessage", "Please select a valid booking time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (isPastDate(bookingDate)) {
            session.setAttribute("errorMessage", "Booking date cannot be in the past.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (isSunday(bookingDate)) {
            session.setAttribute("errorMessage", "Booking cannot be made on Sunday.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (!BookingDAO.isCustomerVehicle(vehiclePlateNum, custID)) {
            session.setAttribute("errorMessage", "Invalid vehicle. Please choose your registered vehicle only.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        // Customer can only submit package IDs available for their race/religion.
        if (!isCustomerAllowedPackage(custID, packageID)) {
            session.setAttribute("errorMessage", "This package is not available for your account.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (!BookingDAO.isDateAvailableForCreate(bookingDate)) {
            session.setAttribute("errorMessage", "This date is fully booked. Please choose another date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        if (!BookingDAO.isDateTimeAvailableForCreate(bookingDate, bookingTime)) {
            session.setAttribute("errorMessage", "This date and time is already booked. Please choose another time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
            return;
        }

        BookingBean booking = new BookingBean();

        booking.setBookingDate(bookingDate);
        booking.setBookingTime(bookingTime);
        booking.setPackageID(packageID);
        booking.setVehiclePlateNum(vehiclePlateNum);

        int row = BookingDAO.createBooking(booking);

        if (row > 0) {
            session.setAttribute("successMessage", "Booking created successfully.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
        } else {
            session.setAttribute("errorMessage", "Booking failed. Please try again.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_FORM);
        }
    }

    // =========================
    // CUSTOMER: UPDATE BOOKING
    // =========================
    private void updateBooking(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws Exception {

        String custID = (String) session.getAttribute("custID");

        String bookingID = request.getParameter("bookingID");
        String bookingDate = request.getParameter("bookingDate");
        String bookingTime = request.getParameter("bookingTime");
        String packageID = request.getParameter("packageID");
        String vehiclePlateNum = request.getParameter("vehiclePlateNum");

        if (isEmpty(bookingID)) {
            session.setAttribute("errorMessage", "Invalid booking ID.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isEmpty(bookingDate) && isEmpty(bookingTime)) {
            session.setAttribute("errorMessage", "Please select a booking date and an available time slot.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isEmpty(bookingDate)) {
            session.setAttribute("errorMessage", "Please select a booking date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isEmpty(bookingTime)) {
            session.setAttribute("errorMessage", "Please select an available booking time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isEmpty(packageID) || isEmpty(vehiclePlateNum)) {
            session.setAttribute("errorMessage", "Please select both a package and vehicle.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        bookingID = bookingID.trim();
        bookingDate = bookingDate.trim();
        bookingTime = bookingTime.trim();
        packageID = packageID.trim();
        vehiclePlateNum = vehiclePlateNum.trim().toUpperCase();

        if (!isValidBookingDate(bookingDate)) {
            session.setAttribute("errorMessage", "Please select a valid booking date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (!isValidBookingTime(bookingTime)) {
            session.setAttribute("errorMessage", "Please select a valid booking time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isPastDate(bookingDate)) {
            session.setAttribute("errorMessage", "Booking date cannot be in the past.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (isSunday(bookingDate)) {
            session.setAttribute("errorMessage", "Booking cannot be updated to Sunday.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (!BookingDAO.isCustomerVehicle(vehiclePlateNum, custID)) {
            session.setAttribute("errorMessage", "Invalid vehicle. Please choose your registered vehicle only.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        // Customer cannot manually update booking to a restricted festive package.
        if (!isCustomerAllowedPackage(custID, packageID)) {
            session.setAttribute("errorMessage", "This package is not available for your account.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (!BookingDAO.isDateAvailableForUpdate(bookingDate, bookingID)) {
            session.setAttribute("errorMessage", "This date is fully booked. Please choose another date.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        if (!BookingDAO.isDateTimeAvailableForUpdate(bookingDate, bookingTime, bookingID)) {
            session.setAttribute("errorMessage", "This date and time is already booked. Please choose another time.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        BookingBean booking = new BookingBean();

        booking.setBookingID(bookingID);
        booking.setBookingDate(bookingDate);
        booking.setBookingTime(bookingTime);
        booking.setPackageID(packageID);
        booking.setVehiclePlateNum(vehiclePlateNum);

        int row = BookingDAO.updateBooking(booking, custID);

        if (row > 0) {
            session.setAttribute("successMessage", "Booking updated successfully.");
        } else {
            session.setAttribute("errorMessage", "Booking cannot be updated because the status is not BOOKED.");
        }

        response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
    }

    // =========================
    // CUSTOMER: DELETE BOOKING
    // =========================
    private void deleteBooking(HttpServletRequest request, HttpServletResponse response, HttpSession session)
            throws Exception {

        String custID = (String) session.getAttribute("custID");
        String bookingID = request.getParameter("bookingID");

        if (isEmpty(bookingID)) {
            session.setAttribute("errorMessage", "Invalid booking ID.");
            response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
            return;
        }

        bookingID = bookingID.trim();

        int row = BookingDAO.deleteBooking(bookingID, custID);

        if (row > 0) {
            session.setAttribute("successMessage", "Booking deleted successfully.");
        } else {
            session.setAttribute("errorMessage", "Booking cannot be deleted because the status is not BOOKED.");
        }

        response.sendRedirect(request.getContextPath() + CUSTOMER_BOOKING_LIST);
    }

    // =========================
    // CHECK CUSTOMER PACKAGE ELIGIBILITY
    // =========================
    private boolean isCustomerAllowedPackage(String custID, String packageID) {

        if (isEmpty(custID) || isEmpty(packageID)) {
            return false;
        }

        ArrayList<PackageBean> packageList = PackageDAO.getCustomerPackage(custID);

        if (packageList == null || packageList.isEmpty()) {
            return false;
        }

        for (PackageBean p : packageList) {
            if (p != null
                    && p.getPackageID() != null
                    && p.getPackageID().equalsIgnoreCase(packageID)) {

                return true;
            }
        }

        return false;
    }

    private boolean isStaffOrOwner(HttpSession session) {
        if (session == null) {
            return false;
        }

        String role = (String) session.getAttribute("role");

        return session.getAttribute("staffID") != null
                || "staff".equalsIgnoreCase(role)
                || "owner".equalsIgnoreCase(role);
    }

    private boolean isEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    private boolean isValidBookingDate(String bookingDate) {
        try {
            LocalDate.parse(bookingDate);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private boolean isSunday(String bookingDate) {
        LocalDate date = LocalDate.parse(bookingDate);
        return date.getDayOfWeek() == DayOfWeek.SUNDAY;
    }

    private boolean isPastDate(String bookingDate) {
        LocalDate selectedDate = LocalDate.parse(bookingDate);
        LocalDate today = LocalDate.now(APP_ZONE);

        return selectedDate.isBefore(today);
    }

    private boolean isValidBookingTime(String bookingTime) {
        if (bookingTime == null) {
            return false;
        }

        return bookingTime.equals("09:00")
                || bookingTime.equals("09:30")
                || bookingTime.equals("10:00")
                || bookingTime.equals("10:30")
                || bookingTime.equals("11:00")
                || bookingTime.equals("11:30")
                || bookingTime.equals("12:00")
                || bookingTime.equals("12:30")
                || bookingTime.equals("13:00")
                || bookingTime.equals("13:30")
                || bookingTime.equals("14:00")
                || bookingTime.equals("14:30")
                || bookingTime.equals("15:00")
                || bookingTime.equals("15:30")
                || bookingTime.equals("16:00")
                || bookingTime.equals("16:30")
                || bookingTime.equals("17:00")
                || bookingTime.equals("17:30")
                || bookingTime.equals("18:00");
    }
}