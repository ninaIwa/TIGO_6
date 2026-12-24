package controller;

import dao.PackageDAO;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URI;
import java.net.URISyntaxException;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Collections;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import person.bean.admin;
import person.bean.customer;
import person.bean.marketer;
import person.bean.packageInfo;

@WebServlet("/packageHandler")
public class packageHandler extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER =
            Logger.getLogger(packageHandler.class.getName());
    private static final String LIST_PAGE = "/PACKAGE/listPackageForm.jsp";
    private static final String ADD_PAGE = "/PACKAGE/packageForm.jsp";
    private static final String UPDATE_PAGE = "/PACKAGE/updatePackageForm.jsp";
    private static final String REMOVE_PAGE = "/PACKAGE/removePackageForm.jsp";
    private static final String CUSTOMER_PACKAGE_PAGE =
            "/BOOKING/standardbookingForm.jsp";
    private static final String REMOVED_STATUS = "Removed";

    private final PackageDAO packageDAO = new PackageDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            HttpSession session = request.getSession(false);
            action = session != null
                    && "Customer".equals(session.getAttribute("authRole"))
                    ? "browse" : "list";
        }
        if ("browse".equals(action)) {
            if (!requirePackageBrowseRole(request, response)) {
                return;
            }
            browsePackages(request, response);
            return;
        }
        if (!requireManagerRole(request, response)) {
            return;
        }
        switch (action) {
            case "list":
                listPackages(request, response);
                break;
            case "view":
                viewPackage(request, response);
                break;
            case "loadUpdate":
                loadUpdateForm(request, response);
                break;
            case "loadRemove":
                loadRemoveForm(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                        "The requested package operation is not supported.");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!requireManagerRole(request, response)) {
            return;
        }

        String action = request.getParameter("action");
        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Choose a package operation.");
            return;
        }
        switch (action) {
            case "add":
                addPackage(request, response);
                break;
            case "update":
                updatePackage(request, response);
                break;
            case "remove":
                removePackage(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                        "The requested package operation is not supported.");
        }
    }

    private boolean requireManagerRole(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("authRole") == null) {
            response.sendRedirect(request.getContextPath()
                    + "/LOGIN/LoginForm.jsp");
            return false;
        }
        Object role = session.getAttribute("authRole");
        if (!(role instanceof String)
                || (!"Admin".equals(role) && !"Marketer".equals(role))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only Admin and Marketer accounts can manage packages.");
            return false;
        }
        if (getAuthenticatedCreatorId(request, (String) role) == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "The authenticated manager account could not be verified.");
            return false;
        }
        return true;
    }

    private boolean requirePackageBrowseRole(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("authRole") == null) {
            response.sendRedirect(request.getContextPath()
                    + "/LOGIN/LoginForm.jsp");
            return false;
        }
        Object role = session.getAttribute("authRole");
        if ("Customer".equals(role)) {
            if (getAuthenticatedCustomerId(request) != null) {
                return true;
            }
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "The authenticated customer account could not be verified.");
            return false;
        }
        if ("Admin".equals(role)) {
            if (getAuthenticatedCreatorId(request, "Admin") != null) {
                return true;
            }
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "The authenticated Admin account could not be verified.");
            return false;
        }
        response.sendError(HttpServletResponse.SC_FORBIDDEN,
                "Only Customer and Admin accounts can browse this package page.");
        return false;
    }

    private void browsePackages(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        request.setAttribute("packageBrowseLoaded", Boolean.TRUE);
        try {
            request.setAttribute("packages", packageDAO.getAvailablePackages());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Unable to retrieve packages for customer browsing.", ex);
            request.setAttribute("packages",
                    Collections.<packageInfo>emptyList());
            request.setAttribute("packageError",
                    "Packages could not be loaded. Please try again.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
        request.getRequestDispatcher(CUSTOMER_PACKAGE_PAGE)
                .forward(request, response);
    }

    private void listPackages(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            List<packageInfo> packages =
                    packageDAO.getAllPackages(request.getParameter("search"));
            request.setAttribute("packages", packages);
            exposeFlashMessage(request);
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to retrieve package list.", ex);
            request.setAttribute("packageError",
                    "Packages could not be retrieved. Please try again.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
        request.getRequestDispatcher(LIST_PAGE).forward(request, response);
    }

    private void viewPackage(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            int packageId = parsePackageId(request.getParameter("package_id"));
            List<packageInfo> packages =
                    packageDAO.getAllPackages(request.getParameter("search"));
            request.setAttribute("packages", packages);
            packageInfo selectedPackage =
                    packageDAO.getPackageById(packageId);
            if (selectedPackage == null) {
                request.setAttribute("packageError",
                        "The selected package was not found.");
            } else {
                request.setAttribute("selectedPackage", selectedPackage);
            }
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to retrieve package details.", ex);
            request.setAttribute("packageError",
                    "Package details could not be retrieved.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
        request.getRequestDispatcher(LIST_PAGE).forward(request, response);
    }

    private void loadUpdateForm(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            request.setAttribute("packages", packageDAO.getAllPackages());
            String packageIdText = request.getParameter("package_id");
            if (packageIdText != null && !packageIdText.trim().isEmpty()) {
                int packageId = parsePackageId(packageIdText);
                packageInfo selectedPackage =
                        packageDAO.getPackageById(packageId);
                if (selectedPackage == null) {
                    request.setAttribute("packageError",
                            "The selected package was not found.");
                } else {
                    request.setAttribute("selectedPackage", selectedPackage);
                }
            }
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to load package for update.", ex);
            request.setAttribute("packageError",
                    "Package details could not be loaded.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
        request.getRequestDispatcher(UPDATE_PAGE).forward(request, response);
    }

    private void loadRemoveForm(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        try {
            request.setAttribute("packages", packageDAO.getAllPackages());
            String packageIdText = request.getParameter("package_id");
            if (packageIdText != null && !packageIdText.trim().isEmpty()) {
                int packageId = parsePackageId(packageIdText);
                packageInfo selectedPackage =
                        packageDAO.getPackageById(packageId);
                if (selectedPackage == null) {
                    request.setAttribute("packageError",
                            "The selected package was not found.");
                } else {
                    request.setAttribute("selectedPackage", selectedPackage);
                }
            }
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to load packages for removal.", ex);
            request.setAttribute("packageError",
                    "Packages could not be loaded for removal.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
        request.getRequestDispatcher(REMOVE_PAGE).forward(request, response);
    }

    private void addPackage(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        packageInfo packageData;
        try {
            packageData = readPackageForm(request);
            validatePackage(packageData);
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            request.getRequestDispatcher(ADD_PAGE).forward(request, response);
            return;
        }

        String role = (String) request.getSession(false)
                .getAttribute("authRole");
        Integer creatorId = getAuthenticatedCreatorId(request, role);
        if (creatorId == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "The authenticated creator account could not be verified.");
            return;
        }

        try {
            int packageId =
                    packageDAO.addPackage(packageData, role, creatorId);
            setFlashMessage(request, "Package #" + packageId
                    + " was added successfully.");
            redirectToList(request, response);
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to add package.", ex);
            request.setAttribute("packageError",
                    "The package could not be saved. Please try again.");
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            request.getRequestDispatcher(ADD_PAGE).forward(request, response);
        }
    }

    private void updatePackage(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        packageInfo packageData;
        try {
            packageData = readPackageForm(request);
            packageData.setPackageId(
                    parsePackageId(request.getParameter("package_id")));
            validatePackage(packageData);
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
            loadUpdateOptions(request);
            loadSelectedPackageForUpdate(request);
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            request.getRequestDispatcher(UPDATE_PAGE).forward(request, response);
            return;
        }

        try {
            if (!packageDAO.updatePackage(packageData)) {
                request.setAttribute("packageError",
                        "The package no longer exists or has already been removed.");
                request.setAttribute("selectedPackage", packageData);
                loadUpdateOptions(request);
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                request.getRequestDispatcher(UPDATE_PAGE)
                        .forward(request, response);
                return;
            }
            setFlashMessage(request, "Package #" + packageData.getPackageId()
                    + " was updated successfully.");
            redirectToList(request, response);
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to update package.", ex);
            request.setAttribute("packageError",
                    "The package could not be updated. Please try again.");
            request.setAttribute("selectedPackage", packageData);
            loadUpdateOptions(request);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            request.getRequestDispatcher(UPDATE_PAGE).forward(request, response);
        }
    }

    private void removePackage(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        int packageId;
        try {
            packageId = parsePackageId(request.getParameter("package_id"));
        } catch (IllegalArgumentException ex) {
            request.setAttribute("packageError", ex.getMessage());
            loadRemoveOptions(request);
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            request.getRequestDispatcher(REMOVE_PAGE).forward(request, response);
            return;
        }

        try {
            if (!packageDAO.removePackage(packageId)) {
                request.setAttribute("packageError",
                        "The package no longer exists or has already been removed.");
                loadRemoveOptions(request);
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                request.getRequestDispatcher(REMOVE_PAGE)
                        .forward(request, response);
                return;
            }
            setFlashMessage(request, "Package #" + packageId
                    + " was removed from the active package list.");
            redirectToList(request, response);
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE, "Unable to remove package.", ex);
            request.setAttribute("packageError",
                    "The package could not be removed. Please try again.");
            loadRemoveOptions(request);
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            request.getRequestDispatcher(REMOVE_PAGE).forward(request, response);
        }
    }

    private packageInfo readPackageForm(HttpServletRequest request) {
        packageInfo packageData = new packageInfo();
        packageData.setPackageName(requiredText(request, "package_name", 150));
        packageData.setPackageType(requiredText(request, "package_type", 20));
        packageData.setTripLocation(
                requiredText(request, "trip_location", 150));
        packageData.setDescription(requiredText(request, "description", -1));
        packageData.setAvailabilityStart(parseDate(
                requiredText(request, "availability_start", 10),
                "Availability start"));
        packageData.setAvailabilityEnd(parseDate(
                requiredText(request, "availability_end", 10),
                "Availability end"));
        packageData.setDurationDays(parseSmallint(
                requiredText(request, "duration_days", 5),
                "Duration days", 1));
        packageData.setDurationNights(parseSmallint(
                requiredText(request, "duration_nights", 5),
                "Duration nights", 0));
        packageData.setPricePerPax(
                parsePrice(request.getParameter("price_per_pax")));
        packageData.setCapacity(
                parseCapacity(request.getParameter("capacity")));
        packageData.setMealOption(
                optionalText(request.getParameter("meal_option"), 50));
        packageData.setImageUrl(
                optionalText(request.getParameter("image_url"), 500));
        packageData.setPackageStatus(
                requiredText(request, "package_status", 20));
        return packageData;
    }

    private String requiredText(HttpServletRequest request, String name,
            int maxLength) {
        String value = request.getParameter(name);
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException(
                    "The " + name.replace('_', ' ') + " field is required.");
        }
        String normalized = value.trim();
        if (maxLength > 0 && normalized.length() > maxLength) {
            throw new IllegalArgumentException(
                    "The " + name.replace('_', ' ') + " field is too long.");
        }
        return normalized;
    }

    private String optionalText(String value, int maxLength) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        String normalized = value.trim();
        if (normalized.length() > maxLength) {
            throw new IllegalArgumentException(
                    "An optional package field exceeds its maximum length.");
        }
        return normalized;
    }

    private Date parseDate(String value, String label) {
        try {
            return Date.valueOf(LocalDate.parse(value));
        } catch (DateTimeParseException ex) {
            throw new IllegalArgumentException(
                    label + " must be a valid date.");
        }
    }

    private short parseSmallint(String value, String label, int minimum) {
        try {
            int number = Integer.parseInt(value);
            if (number < minimum || number > Short.MAX_VALUE) {
                throw new IllegalArgumentException(label
                        + " must be between " + minimum + " and "
                        + Short.MAX_VALUE + ".");
            }
            return (short) number;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(
                    label + " must be a whole number.");
        }
    }

    private BigDecimal parsePrice(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            BigDecimal price = new BigDecimal(value.trim())
                    .setScale(2, RoundingMode.UNNECESSARY);
            if (price.signum() <= 0 || price.precision() > 10) {
                throw new IllegalArgumentException(
                        "Price per pax must be greater than zero and fit DECIMAL(10,2).");
            }
            return price;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(
                    "Price per pax must be a valid decimal amount.");
        } catch (ArithmeticException ex) {
            throw new IllegalArgumentException(
                    "Price per pax may have no more than two decimal places.");
        }
    }

    private Integer parseCapacity(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            int capacity = Integer.parseInt(value.trim());
            if (capacity <= 0) {
                throw new IllegalArgumentException(
                        "Pax capacity must be greater than zero.");
            }
            return Integer.valueOf(capacity);
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(
                    "Pax capacity must be a whole number.");
        }
    }

    private void validatePackage(packageInfo packageData) {
        if (!"standard".equals(packageData.getPackageType())
                && !"custom".equals(packageData.getPackageType())) {
            throw new IllegalArgumentException(
                    "Choose Standard or Custom as the package type.");
        }
        if (packageData.getAvailabilityEnd()
                .before(packageData.getAvailabilityStart())) {
            throw new IllegalArgumentException(
                    "Availability end must be on or after availability start.");
        }
        if (packageData.getPricePerPax() != null
                && packageData.getPricePerPax().signum() <= 0) {
            throw new IllegalArgumentException(
                    "Price per pax must be greater than zero.");
        }
        if (packageData.getCapacity() != null
                && packageData.getCapacity().intValue() <= 0) {
            throw new IllegalArgumentException(
                    "Pax capacity must be greater than zero.");
        }
        if ("standard".equals(packageData.getPackageType())
                && (packageData.getPricePerPax() == null
                || packageData.getCapacity() == null
                || packageData.getMealOption() == null)) {
            throw new IllegalArgumentException(
                    "Standard packages require a price, capacity and meal option.");
        }
        String mealOption = packageData.getMealOption();
        if (mealOption != null
                && !("Breakfast".equals(mealOption)
                || "Lunch".equals(mealOption)
                || "Dinner".equals(mealOption)
                || "All Meals".equals(mealOption)
                || "No Meals".equals(mealOption))) {
            throw new IllegalArgumentException(
                    "Choose a valid meal option.");
        }
        String status = packageData.getPackageStatus();
        if (!("Draft".equals(status) || "Live".equals(status))) {
            throw new IllegalArgumentException(
                    "Choose Draft or Live as the package status.");
        }
        validateImageUrl(packageData.getImageUrl());
    }

    private void validateImageUrl(String imageUrl) {
        if (imageUrl == null) {
            return;
        }
        try {
            URI uri = new URI(imageUrl);
            String scheme = uri.getScheme();
            if (!uri.isAbsolute() || uri.getHost() == null
                    || !("http".equalsIgnoreCase(scheme)
                    || "https".equalsIgnoreCase(scheme))) {
                throw new IllegalArgumentException(
                        "Image URL must be an absolute HTTP or HTTPS URL.");
            }
        } catch (URISyntaxException ex) {
            throw new IllegalArgumentException(
                    "Image URL is not valid.");
        }
    }

    private int parsePackageId(String value) {
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException("Select a package.");
        }
        try {
            int packageId = Integer.parseInt(value.trim());
            if (packageId <= 0) {
                throw new IllegalArgumentException(
                        "The package ID must be a positive number.");
            }
            return packageId;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException(
                    "The package ID is invalid.");
        }
    }

    private Integer getAuthenticatedCreatorId(HttpServletRequest request,
            String role) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object authId = session.getAttribute("authId");
        Object authUser = session.getAttribute("authUser");
        if (!(authId instanceof Integer)) {
            return null;
        }
        int sessionId = ((Integer) authId).intValue();
        if ("Admin".equals(role) && authUser instanceof admin) {
            int beanId = ((admin) authUser).getAdminId();
            return beanId == sessionId ? Integer.valueOf(beanId) : null;
        }
        if ("Marketer".equals(role) && authUser instanceof marketer) {
            int beanId = ((marketer) authUser).getMarketerId();
            return beanId == sessionId ? Integer.valueOf(beanId) : null;
        }
        return null;
    }

    private Integer getAuthenticatedCustomerId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object authId = session.getAttribute("authId");
        Object authUser = session.getAttribute("authUser");
        if (!(authId instanceof Integer) || !(authUser instanceof customer)) {
            return null;
        }
        int sessionId = ((Integer) authId).intValue();
        int beanId = ((customer) authUser).getCustomerId();
        return beanId > 0 && beanId == sessionId
                ? Integer.valueOf(beanId) : null;
    }

    private void loadUpdateOptions(HttpServletRequest request) {
        try {
            request.setAttribute("packages", packageDAO.getAllPackages());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Unable to reload package choices for update.", ex);
            request.setAttribute("packageError",
                    "Package choices could not be reloaded.");
        }
    }

    private void loadSelectedPackageForUpdate(HttpServletRequest request) {
        try {
            int packageId = parsePackageId(
                    request.getParameter("package_id"));
            packageInfo selectedPackage =
                    packageDAO.getPackageById(packageId);
            if (selectedPackage != null) {
                request.setAttribute("selectedPackage", selectedPackage);
            }
        } catch (IllegalArgumentException ex) {
            LOGGER.log(Level.FINE,
                    "No valid package ID was available after update validation.",
                    ex);
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Unable to reload selected package after validation.", ex);
        }
    }

    private void loadRemoveOptions(HttpServletRequest request) {
        try {
            request.setAttribute("packages", packageDAO.getAllPackages());
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Unable to reload package choices for removal.", ex);
            request.setAttribute("packageError",
                    "Package choices could not be reloaded.");
        }
    }

    private void exposeFlashMessage(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        Object message = session.getAttribute("packageMessage");
        if (message instanceof String) {
            request.setAttribute("packageMessage", message);
            session.removeAttribute("packageMessage");
        }
    }

    private void setFlashMessage(HttpServletRequest request, String message) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.setAttribute("packageMessage", message);
        }
    }

    private void redirectToList(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath()
                + "/packageHandler?action=list");
    }
}
