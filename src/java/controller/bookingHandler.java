/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import java.util.logging.Level;
import java.util.logging.Logger;
import java.sql.Connection;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import person.bean.admin;
import person.bean.customer;
import person.bean.marketer;
import util.DBConnection;

@WebServlet("/bookingHandler")
public class bookingHandler extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER =
            Logger.getLogger(bookingHandler.class.getName());

    private boolean databaseConfigured;
    private String databaseMessage;

    private static class PackageInfo {
        private final LocalDate availabilityStart;
        private final LocalDate availabilityEnd;
        private final int capacity;
        private final int alreadyBooked;
        private final int minimumPassengers;
        private final double pricePerPassenger;
        private final boolean coastal;
        private final boolean highland;

        private PackageInfo(String availabilityStart, String availabilityEnd,
                int capacity, int alreadyBooked, int minimumPassengers,
                double pricePerPassenger, boolean coastal, boolean highland) {
            this.availabilityStart = LocalDate.parse(availabilityStart);
            this.availabilityEnd = LocalDate.parse(availabilityEnd);
            this.capacity = capacity;
            this.alreadyBooked = alreadyBooked;
            this.minimumPassengers = minimumPassengers;
            this.pricePerPassenger = pricePerPassenger;
            this.coastal = coastal;
            this.highland = highland;
        }
    }

    @Override
    public void init() throws ServletException {
        initializeJdbc();
    }

    private void initializeJdbc() {
        try {
            try (Connection connection = openConnection()) {
                databaseConfigured = connection.isValid(2);
            }
            if (!databaseConfigured) {
                databaseMessage =
                        "The configured TIGO database connection is unavailable.";
            }
        } catch (SQLException ex) {
            databaseMessage =
                    "The configured TIGO database connection could not be opened.";
            LOGGER.log(Level.SEVERE, databaseMessage, ex);
        }
    }

    private Connection openConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    private String getOperation(HttpServletRequest request) {
        String operation = request.getParameter("operation");
        if (operation == null || operation.trim().length() == 0) {
            operation = request.getParameter("op");
        }
        if ("1".equals(operation)) {
            return "standardBooking";
        }
        if ("2".equals(operation)) {
            return "customBooking";
        }
        if ("3".equals(operation)) {
            return "cancelBooking";
        }
        if ("4".equals(operation)) {
            return "viewBooking";
        }
        return operation;
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if ("viewBooking".equals(getOperation(request))) {
            viewBooking(request, response);
            return;
        }
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                "Only booking details can be requested with GET.");
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String operation = getOperation(request);
        if (operation == null) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Choose a booking operation.");
            return;
        }

        switch (operation) {
            case "standardBooking":
                insertStandardBooking(request, response);
                break;
            case "customBooking":
                insertCustomBooking(request, response);
                break;
            case "cancelBooking":
                cancelBooking(request, response);
                break;
            case "viewBooking":
                viewBooking(request, response);
                break;
            default:
                sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                        "The requested booking operation is not supported.");
        }
    }

    private void insertStandardBooking(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        String packageId = requiredParameter(request, "packageId");
        String startText = requiredParameter(request, "startDate");
        String endText = requiredParameter(request, "endDate");
        String paxText = requiredParameter(request, "pax");
        String specialRequests = optionalParameter(request, "specialRequests");

        if (packageId == null || startText == null || endText == null || paxText == null) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Package, travel dates, and passenger quantity are required.");
            return;
        }
        if (!packageId.matches("[A-Za-z0-9_-]{1,100}")) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "The selected package identifier is invalid.");
            return;
        }

        LocalDate startDate;
        LocalDate endDate;
        int passengers;
        try {
            startDate = LocalDate.parse(startText);
            endDate = LocalDate.parse(endText);
            passengers = Integer.parseInt(paxText);
        } catch (DateTimeParseException | NumberFormatException ex) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Enter valid travel dates and a whole-number passenger quantity.");
            return;
        }
        if (endDate.isBefore(startDate)) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "The end date must be on or after the start date.");
            return;
        }
        if (passengers < 1 || passengers > 50) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Passenger quantity must be between 1 and 50.");
            return;
        }
        if (specialRequests.length() > 500) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Special requests must not exceed 500 characters.");
            return;
        }

        PackageInfo packageInfo = findPackage(packageId);
        if (packageInfo == null) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "The selected package is not in the current TIGO package list.");
            return;
        }
        if (startDate.isBefore(packageInfo.availabilityStart)
                || startDate.isAfter(packageInfo.availabilityEnd)
                || endDate.isBefore(packageInfo.availabilityStart)
                || endDate.isAfter(packageInfo.availabilityEnd)) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Travel dates must fall within the selected package's availability.");
            return;
        }
        int remainingPassengers = packageInfo.capacity - packageInfo.alreadyBooked;
        if (passengers < packageInfo.minimumPassengers
                || passengers > remainingPassengers) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Passenger quantity must be between "
                    + packageInfo.minimumPassengers + " and "
                    + remainingPassengers + " for the selected package.");
            return;
        }

        BigDecimal subtotal = BigDecimal.valueOf(packageInfo.pricePerPassenger)
                .multiply(BigDecimal.valueOf(passengers));
        BigDecimal seasonalDiscount = BigDecimal.ZERO;
        LocalDate today = LocalDate.now();
        boolean coastalOfferPeriod = !today.isBefore(LocalDate.of(2026, 11, 1))
                && !today.isAfter(LocalDate.of(2026, 12, 20));
        boolean highlandTravelPeriod = !startDate.isBefore(LocalDate.of(2027, 2, 1))
                && !endDate.isAfter(LocalDate.of(2027, 4, 30));
        if (packageInfo.coastal && coastalOfferPeriod) {
            seasonalDiscount = subtotal.min(BigDecimal.valueOf(180));
        } else if (packageInfo.highland && highlandTravelPeriod) {
            seasonalDiscount = subtotal.multiply(BigDecimal.valueOf(0.15))
                    .setScale(2, RoundingMode.HALF_UP);
        }
        BigDecimal groupDiscount = BigDecimal.ZERO;
        if (seasonalDiscount.compareTo(BigDecimal.ZERO) == 0) {
            if (passengers >= 25) {
                groupDiscount = BigDecimal.valueOf(50);
            } else if (passengers >= 5) {
                groupDiscount = BigDecimal.valueOf(10);
            }
        }
        BigDecimal total = subtotal.subtract(seasonalDiscount)
                .subtract(groupDiscount).max(BigDecimal.ZERO);

        sendNotSaved(response, "Standard booking fields are valid for the "
                + "project's sample package catalog. The estimated total is RM "
                + total.setScale(2, RoundingMode.HALF_UP).toPlainString()
                + ". The booking was not saved.");
    }

    private void insertCustomBooking(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        String destination = requiredParameter(request, "destination");
        String participantsText = requiredParameter(request, "participants");
        String startText = requiredParameter(request, "startDate");
        String endText = requiredParameter(request, "endDate");
        String transportation = requiredParameter(request, "transportation");
        String meal = requiredParameter(request, "meal");
        String hotel = requiredParameter(request, "hotel");
        String specialRequests = optionalParameter(request, "specialRequests");
        String description = optionalParameter(request, "description");

        if (destination == null || participantsText == null || startText == null
                || endText == null || transportation == null || meal == null
                || hotel == null) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Destination, dates, participants, transportation, meal, "
                    + "and preferred hotel are required.");
            return;
        }
        if (destination.length() > 100 || hotel.length() > 150) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Destination or preferred hotel exceeds the allowed length.");
            return;
        }
        if (!isOneOf(transportation, "Private car", "Coach", "Flight", "Ferry",
                "Flexible / please advise")) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Choose a transportation option shown on the form.");
            return;
        }
        if (!isOneOf(meal, "Local cuisine", "Vegetarian", "Halal", "Vegan",
                "No preference")) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Choose a meal option shown on the form.");
            return;
        }

        LocalDate startDate;
        LocalDate endDate;
        int participants;
        try {
            startDate = LocalDate.parse(startText);
            endDate = LocalDate.parse(endText);
            participants = Integer.parseInt(participantsText);
        } catch (DateTimeParseException | NumberFormatException ex) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Enter valid travel dates and a whole-number participant count.");
            return;
        }
        if (endDate.isBefore(startDate)) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "The end date must be after the start date.");
            return;
        }
        if (participants < 1 || participants > 50) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Participant quantity must be between 1 and 50.");
            return;
        }
        if (specialRequests.length() > 1000 || description.length() > 1500) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "Special requests or trip description exceeds the form limit.");
            return;
        }

        sendNotSaved(response, "Custom trip fields are valid, but no persisted "
                + "hotel/transport inventory or Booking database schema is "
                + "configured. The request was not saved and the hotel choice "
                + "could not be checked against availability.");
    }

    private void cancelBooking(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        String bookingId = requiredParameter(request, "bookingId");
        if (bookingId == null
                || !bookingId.matches("[A-Za-z0-9_-]{1,100}")) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "A valid booking ID is required for cancellation.");
            return;
        }

        customer signedInCustomer = getSignedInCustomer(request.getSession(false));
        if (signedInCustomer == null || signedInCustomer.getCustomerId() <= 0) {
            sendMessage(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "Sign in as the booking's customer before requesting cancellation.");
            return;
        }
        sendNotSaved(response, "The customer was authenticated, but this project "
                + "has no Booking table schema to check ownership or cancellation "
                + "eligibility. The booking was not cancelled.");
    }

    private void viewBooking(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        String bookingId = requiredParameter(request, "bookingId");
        if (bookingId == null
                || !bookingId.matches("[A-Za-z0-9_-]{1,100}")) {
            sendMessage(response, HttpServletResponse.SC_BAD_REQUEST,
                    "A valid booking ID is required.");
            return;
        }

        HttpSession session = request.getSession(false);
        customer signedInCustomer = getSignedInCustomer(session);
        boolean hasRoleAccess = signedInCustomer != null
                || getSignedInAdmin(session) != null
                || getSignedInMarketer(session) != null;
        if (!hasRoleAccess) {
            sendMessage(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "Sign in with an authorised TIGO account to view bookings.");
            return;
        }
        sendNotSaved(response, "The request was received, but booking details "
                + "cannot be retrieved because this project has no Booking table "
                + "schema or configured database operation.");
    }

    private customer getSignedInCustomer(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object value = session.getAttribute("customer");
        return value instanceof customer ? (customer) value : null;
    }

    private admin getSignedInAdmin(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object value = session.getAttribute("admin");
        return value instanceof admin ? (admin) value : null;
    }

    private marketer getSignedInMarketer(HttpSession session) {
        if (session == null) {
            return null;
        }
        Object value = session.getAttribute("marketer");
        return value instanceof marketer ? (marketer) value : null;
    }

    private String requiredParameter(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        if (value == null) {
            return null;
        }
        value = value.trim();
        return value.length() == 0 ? null : value;
    }

    private String optionalParameter(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }

    private boolean isOneOf(String value, String... allowedValues) {
        Set<String> allowed = new HashSet<String>(Arrays.asList(allowedValues));
        return allowed.contains(value);
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().length() == 0;
    }

    /*
     * These four package values mirror the package cards currently embedded
     * in customer-standard-booking.html. They are demo values, not a live
     * administrator-managed catalog.
     */
    private PackageInfo findPackage(String packageId) {
        if ("island-of-legends".equals(packageId)) {
            return new PackageInfo("2027-03-12", "2027-03-15",
                    12, 2, 2, 1280, true, false);
        }
        if ("edge-of-the-wild".equals(packageId)) {
            return new PackageInfo("2027-04-08", "2027-04-12",
                    10, 2, 2, 2450, false, true);
        }
        if ("quieter-kind-of-wild".equals(packageId)) {
            return new PackageInfo("2027-05-21", "2027-05-23",
                    14, 3, 2, 890, false, true);
        }
        if ("where-the-tide-turns".equals(packageId)) {
            return new PackageInfo("2027-06-10", "2027-06-13",
                    12, 0, 2, 1590, true, false);
        }
        return null;
    }

    private void sendNotSaved(HttpServletResponse response, String message)
            throws IOException {
        String databaseStatus = databaseConfigured
                ? "MySQL is reachable, but no verified booking schema is available."
                : databaseMessage == null
                        ? "MySQL is not configured."
                        : databaseMessage;
        sendMessage(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                message + " " + databaseStatus);
    }

    private void sendMessage(HttpServletResponse response, int status,
            String message) throws IOException {
        response.setStatus(status);
        response.setContentType("text/html;charset=UTF-8");
        String contextPath = response.encodeURL(
                getServletContext().getContextPath() + "/BOOKING/viewBoooking.jsp");
        response.getWriter().println("<!doctype html><html lang=\"en\"><head>"
                + "<meta charset=\"utf-8\"><title>TIGO Booking</title></head>"
                + "<body><main><h1>TIGO Booking</h1><p>"
                + escapeHtml(message)
                + "</p><p><a href=\"" + escapeHtml(contextPath)
                + "\">Return to bookings</a></p></main></body></html>");
    }

    private String escapeHtml(String value) {
        return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    @Override
    public String getServletInfo() {
        return "Validates TIGO booking requests and reports persistence status.";
    }
}
