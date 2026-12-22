package vehicleBooking.servlet.owner;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.util.ArrayList;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import vehicleBooking.ConnectionManager;
import vehicleBooking.bean.BookingBean;
import vehicleBooking.bean.CustomerBean;
import vehicleBooking.bean.PackageBean;

@WebServlet("/ReportController")
public class ReportController extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public ReportController() {
        super();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Verify login and role
        if (session == null || session.getAttribute("role") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        if (!"staff".equalsIgnoreCase(role) && !"owner".equalsIgnoreCase(role)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String period = request.getParameter("period");
        String specificDate = request.getParameter("specificDate");
        String yearStr = request.getParameter("year");
        String monthStr = request.getParameter("month");
        String weekStart = request.getParameter("weekStart");

        LocalDate today = LocalDate.now();
        int selectedYear = today.getYear();
        int selectedMonth = today.getMonthValue();

        try {
            if (yearStr != null && !yearStr.trim().isEmpty()) {
                selectedYear = Integer.parseInt(yearStr.trim());
            }
            if (monthStr != null && !monthStr.trim().isEmpty()) {
                selectedMonth = Integer.parseInt(monthStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        ArrayList<BookingBean> bookingList = new ArrayList<>();
        ArrayList<PackageBean> packageList = new ArrayList<>();
        ArrayList<CustomerBean> customerList = new ArrayList<>();

        String reportTitle = "Please select report type";
        String rangeLabel = "";
        boolean generated = false;

        try {
            // Load base list for Package and Customer details
            packageList = getAllPackages();
            customerList = getAllCustomers();

            if (period != null && !period.trim().isEmpty()) {
                generated = true;

                if ("daily".equalsIgnoreCase(period) || "date".equalsIgnoreCase(period)) {
                    reportTitle = "Daily Report";
                    if (specificDate != null && !specificDate.trim().isEmpty()) {
                        rangeLabel = "Date: " + specificDate;
                        bookingList = getBookingsByDate(specificDate.trim());
                    }
                } else if ("monthly".equalsIgnoreCase(period)) {
                    reportTitle = "Monthly Report";
                    rangeLabel = String.format("Month: %02d/%d", selectedMonth, selectedYear);
                    bookingList = getBookingsByMonth(selectedYear, selectedMonth);
                } else if ("weekly".equalsIgnoreCase(period)) {
                    reportTitle = "Weekly Report";
                    if (weekStart != null && !weekStart.trim().isEmpty()) {
                        rangeLabel = "Week Starting: " + weekStart;
                        bookingList = getBookingsByWeek(weekStart.trim());
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        // Set attributes for staffReport.jsp
        request.setAttribute("bookingList", bookingList);
        request.setAttribute("packageList", packageList);
        request.setAttribute("customerList", customerList);
        request.setAttribute("period", period);
        request.setAttribute("reportTitle", reportTitle);
        request.setAttribute("rangeLabel", rangeLabel);
        request.setAttribute("selectedDate", specificDate);
        request.setAttribute("selectedYear", selectedYear);
        request.setAttribute("selectedMonth", selectedMonth);
        request.setAttribute("selectedWeekStart", weekStart);
        request.setAttribute("generated", generated);

        // Forward to the report page
        request.getRequestDispatcher("/staff_owner/report/staffReport.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    // ==========================================
    // DATABASE QUERY METHODS
    // ==========================================

    private ArrayList<BookingBean> getBookingsByDate(String dateStr) throws Exception {
        ArrayList<BookingBean> list = new ArrayList<>();
        String sql = "SELECT b.BOOKINGID, TO_CHAR(b.BOOKINGDATE, 'YYYY-MM-DD') AS BDATE, " +
                     "b.BOOKINGTIME, b.BOOKINGSTATUS, " +
                     "c.CUSTNAME, v.VEHICLEPLATENUM, v.VEHICLEMODEL, " +
                     "p.PACKAGENAME, p.PACKAGEPRICE " +
                     "FROM BOOKING b " +
                     "JOIN VEHICLE v ON b.VEHICLEPLATENUM = v.VEHICLEPLATENUM " +
                     "JOIN CUSTOMER c ON v.CUSTID = c.CUSTID " +
                     "JOIN PACKAGE p ON b.PACKAGEID = p.PACKAGEID " +
                     "WHERE TRUNC(b.BOOKINGDATE) = TO_DATE(?, 'YYYY-MM-DD') " +
                     "ORDER BY b.BOOKINGTIME ASC";

        try (Connection con = ConnectionManager.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, dateStr);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs));
                }
            }
        }
        return list;
    }

    private ArrayList<BookingBean> getBookingsByMonth(int year, int month) throws Exception {
        ArrayList<BookingBean> list = new ArrayList<>();
        String sql = "SELECT b.BOOKINGID, TO_CHAR(b.BOOKINGDATE, 'YYYY-MM-DD') AS BDATE, " +
                     "b.BOOKINGTIME, b.BOOKINGSTATUS, " +
                     "c.CUSTNAME, v.VEHICLEPLATENUM, v.VEHICLEMODEL, " +
                     "p.PACKAGENAME, p.PACKAGEPRICE " +
                     "FROM BOOKING b " +
                     "JOIN VEHICLE v ON b.VEHICLEPLATENUM = v.VEHICLEPLATENUM " +
                     "JOIN CUSTOMER c ON v.CUSTID = c.CUSTID " +
                     "JOIN PACKAGE p ON b.PACKAGEID = p.PACKAGEID " +
                     "WHERE EXTRACT(YEAR FROM b.BOOKINGDATE) = ? " +
                     "AND EXTRACT(MONTH FROM b.BOOKINGDATE) = ? " +
                     "ORDER BY b.BOOKINGDATE ASC, b.BOOKINGTIME ASC";

        try (Connection con = ConnectionManager.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, year);
            ps.setInt(2, month);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs));
                }
            }
        }
        return list;
    }

    private ArrayList<BookingBean> getBookingsByWeek(String weekStartDate) throws Exception {
        ArrayList<BookingBean> list = new ArrayList<>();
        String sql = "SELECT b.BOOKINGID, TO_CHAR(b.BOOKINGDATE, 'YYYY-MM-DD') AS BDATE, " +
                     "b.BOOKINGTIME, b.BOOKINGSTATUS, " +
                     "c.CUSTNAME, v.VEHICLEPLATENUM, v.VEHICLEMODEL, " +
                     "p.PACKAGENAME, p.PACKAGEPRICE " +
                     "FROM BOOKING b " +
                     "JOIN VEHICLE v ON b.VEHICLEPLATENUM = v.VEHICLEPLATENUM " +
                     "JOIN CUSTOMER c ON v.CUSTID = c.CUSTID " +
                     "JOIN PACKAGE p ON b.PACKAGEID = p.PACKAGEID " +
                     "WHERE TRUNC(b.BOOKINGDATE) BETWEEN TO_DATE(?, 'YYYY-MM-DD') " +
                     "AND TO_DATE(?, 'YYYY-MM-DD') + 6 " +
                     "ORDER BY b.BOOKINGDATE ASC, b.BOOKINGTIME ASC";

        try (Connection con = ConnectionManager.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, weekStartDate);
            ps.setString(2, weekStartDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBooking(rs));
                }
            }
        }
        return list;
    }

    private BookingBean mapBooking(ResultSet rs) throws Exception {
        BookingBean b = new BookingBean();
        b.setBookingID(rs.getString("BOOKINGID"));
        b.setBookingDate(rs.getString("BDATE"));
        b.setBookingTime(rs.getString("BOOKINGTIME"));
        b.setBookingStatus(rs.getString("BOOKINGSTATUS"));
        b.setCustName(rs.getString("CUSTNAME"));
        b.setVehiclePlateNum(rs.getString("VEHICLEPLATENUM"));
        b.setVehicleModel(rs.getString("VEHICLEMODEL"));
        b.setPackageName(rs.getString("PACKAGENAME"));
        b.setPackagePrice(rs.getDouble("PACKAGEPRICE"));
        return b;
    }

    private ArrayList<PackageBean> getAllPackages() {
        ArrayList<PackageBean> list = new ArrayList<>();
        String sql = "SELECT PACKAGEID, PACKAGENAME, PACKAGEDESC, PACKAGEPRICE, PACKAGESTATUS FROM PACKAGE ORDER BY PACKAGEID";

        try (Connection con = ConnectionManager.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                PackageBean p = new PackageBean();
                p.setPackageID(rs.getString("PACKAGEID"));
                p.setPackageName(rs.getString("PACKAGENAME"));
                p.setPackageDesc(rs.getString("PACKAGEDESC"));
                p.setPackagePrice(rs.getDouble("PACKAGEPRICE"));
                p.setPackageStatus(rs.getString("PACKAGESTATUS"));
                list.add(p);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private ArrayList<CustomerBean> getAllCustomers() {
        ArrayList<CustomerBean> list = new ArrayList<>();
        String sql = "SELECT CUSTID, CUSTNAME, CUSTUSERNAME, CUSTEMAIL, CUSTPHONENUM FROM CUSTOMER ORDER BY CUSTID";

        try (Connection con = ConnectionManager.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                CustomerBean c = new CustomerBean();
                c.setCustID(rs.getString("CUSTID"));
                c.setCustName(rs.getString("CUSTNAME"));
                c.setCustUsername(rs.getString("CUSTUSERNAME"));
                c.setCustEmail(rs.getString("CUSTEMAIL"));
                c.setCustPhoneNum(rs.getString("CUSTPHONENUM"));
                list.add(c);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}