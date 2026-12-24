package controller;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Base64;
import java.util.List;
import java.util.Locale;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.mail.Authenticator;
import javax.mail.Message;
import javax.mail.MessagingException;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import dao.AccountDAO;
import person.bean.admin;
import person.bean.customer;
import person.bean.marketer;
import util.DBConnection;

@WebServlet("/authHandler")
public class authHandler extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final Logger LOGGER =
            Logger.getLogger(authHandler.class.getName());
    private static final int PBKDF2_ITERATIONS = 120000;
    private static final int RESET_TOKEN_BYTES = 32;
    private static final long RESET_TOKEN_LIFETIME_MS = 15L * 60L * 1000L;
    private static final String EMAIL_PATTERN =
            "^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@"
            + "[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?"
            + "(?:\\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$";
    private static final String PHONE_PATTERN = "\\+?[0-9][0-9 ]{7,19}";

    private final SecureRandom secureRandom = new SecureRandom();
    private final AccountDAO accountDAO = new AccountDAO();
    private boolean databaseConfigured;
    private String databaseMessage;
    private String mailHost;
    private String mailPort;
    private String mailUser;
    private String mailPassword;
    private String mailFrom;

    public static class AuthResult {
        private final boolean success;
        private final String message;
        private final String role;
        private final Object account;

        private AuthResult(boolean success, String message, String role,
                Object account) {
            this.success = success;
            this.message = message;
            this.role = role;
            this.account = account;
        }

        public static AuthResult success(String message) {
            return new AuthResult(true, message, null, null);
        }

        public static AuthResult success(String message, String role,
                Object account) {
            return new AuthResult(true, message, role, account);
        }

        public static AuthResult failure(String message) {
            return new AuthResult(false, message, null, null);
        }

        public boolean isSuccess() {
            return success;
        }

        public String getMessage() {
            return message;
        }

        public String getRole() {
            return role;
        }

        public Object getAccount() {
            return account;
        }
    }

    @Override
    public void init() throws ServletException {
        initializeJdbc();
        initializeMail();
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        String operation = getOperation(request);
        if ("manageAccounts".equals(operation)) {
            manageAccounts(request, response);
            return;
        }
        if ("logout".equals(operation)) {
            logout(request, response);
            return;
        }
        if ("selectForgotPassword".equals(operation)) {
            selectForgotPassword();
            request.getRequestDispatcher(
                    "/LOGIN/ForgotPasswordForm.jsp").forward(
                            request, response);
            return;
        }
        response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                "Unsupported authentication operation.");
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        String operation = getOperation(request);
        if ("createManagedAccount".equals(operation)) {
            createManagedAccount(request, response);
            return;
        }
        if ("updateManagedAccount".equals(operation)) {
            updateManagedAccount(request, response);
            return;
        }
        if ("bootstrapAdmin".equals(operation)) {
            bootstrapAdmin(request, response);
            return;
        }
        if ("login".equals(operation)) {
            AuthResult result = login(request.getParameter("email"),
                    request.getParameter("password"), request);
            if (result.isSuccess()) {
                response.sendRedirect(getDashboardUrl(request,
                        result.getRole()));
            } else {
                forwardAuthMessage(request, response,
                        "/LOGIN/LoginForm.jsp", result.getMessage());
            }
            return;
        }
        if ("register".equals(operation)) {
            AuthResult result = register(
                    request.getParameter("fullName"),
                    request.getParameter("phone"),
                    request.getParameter("address"),
                    request.getParameter("email"),
                    request.getParameter("password"),
                    request.getParameter("confirmPassword"));
            if (result.isSuccess()) {
                request.getSession(true).setAttribute("authMessage",
                        result.getMessage());
                response.sendRedirect(request.getContextPath()
                        + "/LOGIN/LoginForm.jsp");
            } else {
                forwardAuthMessage(request, response,
                        "/REGISTER/RegisterForm.jsp",
                        result.getMessage());
            }
            return;
        }
        if ("submitEmail".equals(operation)) {
            AuthResult result = submitEmail(request.getParameter("email"),
                    request.getSession(true), getApplicationBaseUrl(request));
            forwardAuthMessage(request, response,
                    "/LOGIN/ForgotPasswordForm.jsp",
                    result.getMessage());
            return;
        }
        if ("resetPassword".equals(operation)) {
            AuthResult result = resetPassword(
                    request.getParameter("password"),
                    request.getParameter("confirmPassword"),
                    request.getParameter("resetToken"),
                    request.getSession(false));
            if (result.isSuccess()) {
                request.getSession(true).setAttribute("authMessage",
                        result.getMessage());
                response.sendRedirect(request.getContextPath()
                        + "/LOGIN/LoginForm.jsp");
            } else {
                request.setAttribute("resetToken",
                        request.getParameter("resetToken"));
                forwardAuthMessage(request, response,
                        "/LOGIN/ResetPasswordForm.jsp",
                        result.getMessage());
            }
            return;
        }
        response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                "Unsupported authentication operation.");
    }

    public AuthResult login(String email, String password) {
        return authenticate(email, password);
    }

    public AuthResult login(String email, String password,
            HttpSession session) {
        AuthResult result = authenticate(email, password);
        if (result.isSuccess() && session != null) {
            setAuthenticatedSession(session, result);
        }
        return result;
    }

    public AuthResult login(String email, String password,
            HttpServletRequest request) {
        AuthResult result = authenticate(email, password);
        if (result.isSuccess() && request != null) {
            request.getSession(true);
            request.changeSessionId();
            setAuthenticatedSession(request.getSession(false), result);
        }
        return result;
    }

    private AuthResult authenticate(String email, String password) {
        if (isBlank(email) || isBlank(password)) {
            return AuthResult.failure(
                    "Email address and password are required.");
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Authentication is unavailable because the TIGO database is not configured.");
        }

        String normalizedEmail = normalizeEmail(email);
        Object account = findAccount(normalizedEmail);
        if (account == null
                || !verifyPassword(password, getAccountPasswordHash(account))) {
            return AuthResult.failure("Invalid email address or password.");
        }
        if (!"Active".equalsIgnoreCase(getAccountStatus(account))) {
            return AuthResult.failure(
                    "This account is inactive. Please contact TIGO support.");
        }

        String role = getAccountRole(account);
        return AuthResult.success("Login successful.", role, account);
    }

    public AuthResult register(String custName, String custPhoneNumber,
            String custAddress, String custEmail, String custPassword,
            String confirmPassword) {
        AuthResult validation = validateRegistration(custName,
                custPhoneNumber, custAddress, custEmail, custPassword,
                confirmPassword);
        if (!validation.isSuccess()) {
            return validation;
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Registration is unavailable because the TIGO database is not configured.");
        }

        String normalizedEmail = normalizeEmail(custEmail);
        if (accountDAO.emailExistsAcrossAccounts(normalizedEmail)) {
            return AuthResult.failure(
                    "An account with this email address already exists.");
        }

        String passwordHash = hashPassword(custPassword);
        for (int attempt = 0; attempt < 5; attempt++) {
            String customerCode = "TIGO-C" + String.format(
                    Locale.ENGLISH, "%08d", secureRandom.nextInt(100000000));
            customer account = new customer();
            account.setCustomerCode(customerCode);
            account.setFullName(custName.trim());
            account.setPhone(custPhoneNumber.trim());
            account.setAddress(custAddress.trim());
            account.setEmail(normalizedEmail);
            account.setPasswordHash(passwordHash);
            account.setAccountStatus("Active");
            if (accountDAO.registerCustomer(account)) {
                return AuthResult.success(
                        "Registration successful. You can now sign in.");
            }
        }
        return AuthResult.failure(
                "Registration could not be completed. Please try again.");
    }

    private AuthResult createInitialAdmin(String adminName,
            String adminPhoneNumber, String adminEmail, String adminPassword,
            String confirmPassword) {
        AuthResult validation = validateAdminRegistration(adminName,
                adminPhoneNumber, adminEmail, adminPassword, confirmPassword);
        if (!validation.isSuccess()) {
            return validation;
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Initial Admin creation is unavailable because the TIGO database is not configured.");
        }

        String normalizedEmail = normalizeEmail(adminEmail);
        if (accountDAO.emailExistsAcrossAccounts(normalizedEmail)) {
            return AuthResult.failure(
                    "An account with this email address already exists.");
        }

        String passwordHash = hashPassword(adminPassword);
        for (int attempt = 0; attempt < 5; attempt++) {
            String adminCode = "TIGO-A" + String.format(
                    Locale.ENGLISH, "%08d", secureRandom.nextInt(100000000));
            admin account = new admin();
            account.setAdminCode(adminCode);
            account.setFullName(adminName.trim());
            account.setPhone(adminPhoneNumber.trim());
            account.setEmail(normalizedEmail);
            account.setPasswordHash(passwordHash);
            account.setAccountStatus("Active");
            if (accountDAO.registerAdmin(account)) {
                return AuthResult.success(
                        "Initial Admin account created successfully.");
            }
        }
        return AuthResult.failure(
                "The initial Admin account could not be created.");
    }

    private AuthResult validateAdminRegistration(String adminName,
            String adminPhoneNumber, String adminEmail, String adminPassword,
            String confirmPassword) {
        if (isBlank(adminName) || adminName.trim().length() < 2) {
            return AuthResult.failure(
                    "Full name must contain at least 2 characters.");
        }
        if (isBlank(adminPhoneNumber)
                || !adminPhoneNumber.matches(PHONE_PATTERN)) {
            return AuthResult.failure(
                    "Enter a valid phone number containing 8 to 20 digits.");
        }
        if (isBlank(adminEmail)
                || !adminEmail.matches(EMAIL_PATTERN)) {
            return AuthResult.failure("Enter a valid email address.");
        }
        return validatePassword(adminPassword, confirmPassword);
    }

    private void manageAccounts(HttpServletRequest request,
            HttpServletResponse response) throws ServletException, IOException {
        if (!isAdminSession(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Administrator access is required.");
            return;
        }
        loadManagedAccounts(request);
        Object message = request.getSession(false)
                .getAttribute("accountMessage");
        if (message instanceof String) {
            request.setAttribute("accountMessage", message);
            request.getSession(false).removeAttribute("accountMessage");
        }
        request.getRequestDispatcher(
                "/USER ACCOUNTS/admin_user_accounts.jsp").forward(
                        request, response);
    }

    private void createManagedAccount(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        if (!isAdminSession(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Administrator access is required.");
            return;
        }
        String role = request.getParameter("role");
        String status = request.getParameter("accountStatus");
        if (isBlank(status)) {
            status = "Active";
        }
        AuthResult result = createManagedAccount(
                role,
                request.getParameter("fullName"),
                request.getParameter("phone"),
                request.getParameter("email"),
                request.getParameter("password"),
                request.getParameter("confirmPassword"),
                status);
        setAccountMessage(request, result.getMessage());
        response.sendRedirect(request.getContextPath()
                + "/authHandler?operation=manageAccounts");
    }

    private AuthResult createManagedAccount(String role, String fullName,
            String phone, String email, String password,
            String confirmPassword, String status) {
        if (!"Admin".equals(role) && !"Marketer".equals(role)) {
            return AuthResult.failure("Select a valid account role.");
        }
        AuthResult validation = validateAdminRegistration(
                fullName, phone, email, password, confirmPassword);
        if (!validation.isSuccess()) {
            return validation;
        }
        if (!isValidAccountStatus(status)) {
            return AuthResult.failure(
                    "Account status must be Active or Inactive.");
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Account creation is unavailable because the TIGO database is not configured.");
        }

        String normalizedEmail = normalizeEmail(email);
        if (accountDAO.emailExistsAcrossAccounts(normalizedEmail)) {
            return AuthResult.failure(
                    "An account with this email address already exists.");
        }
        String passwordHash = hashPassword(password);
        if ("Admin".equals(role)) {
            for (int attempt = 0; attempt < 5; attempt++) {
                String adminCode = "TIGO-A" + String.format(
                        Locale.ENGLISH, "%08d",
                        secureRandom.nextInt(100000000));
                admin account = new admin();
                account.setAdminCode(adminCode);
                account.setFullName(fullName.trim());
                account.setPhone(phone.trim());
                account.setEmail(normalizedEmail);
                account.setPasswordHash(passwordHash);
                account.setAccountStatus(status);
                if (accountDAO.registerAdditionalAdmin(account)) {
                    return AuthResult.success(
                            "Admin account created successfully.");
                }
            }
            return AuthResult.failure(
                    "The Admin account could not be created.");
        }

        marketer account = new marketer();
        account.setFullName(fullName.trim());
        account.setPhone(phone.trim());
        account.setEmail(normalizedEmail);
        account.setPasswordHash(passwordHash);
        account.setAccountStatus(status);
        if (accountDAO.registerMarketer(account)) {
            return AuthResult.success(
                    "Marketer account created successfully.");
        }
        return AuthResult.failure(
                "The Marketer account could not be created.");
    }

    private void updateManagedAccount(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        if (!isAdminSession(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Administrator access is required.");
            return;
        }
        String role = request.getParameter("role");
        String idValue = request.getParameter("accountId");
        String status = request.getParameter("accountStatus");
        int accountId;
        try {
            accountId = Integer.parseInt(idValue);
        } catch (NumberFormatException ex) {
            setAccountMessage(request,
                    "A valid account ID is required.");
            response.sendRedirect(request.getContextPath()
                    + "/authHandler?operation=manageAccounts");
            return;
        }
        AuthResult result = updateManagedAccount(
                role, accountId,
                request.getParameter("fullName"),
                request.getParameter("phone"),
                request.getParameter("email"),
                status,
                request);
        setAccountMessage(request, result.getMessage());
        response.sendRedirect(request.getContextPath()
                + "/authHandler?operation=manageAccounts");
    }

    private AuthResult updateManagedAccount(String role, int accountId,
            String fullName, String phone, String email, String status,
            HttpServletRequest request) {
        if (!"Admin".equals(role) && !"Marketer".equals(role)) {
            return AuthResult.failure("Select a valid account role.");
        }
        if (accountId <= 0) {
            return AuthResult.failure("A valid account ID is required.");
        }
        if (isBlank(fullName) || fullName.trim().length() < 2) {
            return AuthResult.failure(
                    "Full name must contain at least 2 characters.");
        }
        if (isBlank(phone) || !phone.matches(PHONE_PATTERN)) {
            return AuthResult.failure(
                    "Enter a valid phone number containing 8 to 20 digits.");
        }
        if (isBlank(email) || !email.matches(EMAIL_PATTERN)) {
            return AuthResult.failure("Enter a valid email address.");
        }
        if (!isValidAccountStatus(status)) {
            return AuthResult.failure(
                    "Account status must be Active or Inactive.");
        }
        if ("Admin".equals(role)
                && accountId == getCurrentAdminId(request)
                && "Inactive".equalsIgnoreCase(status)) {
            return AuthResult.failure(
                    "You cannot deactivate your own Admin account.");
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Account updates are unavailable because the TIGO database is not configured.");
        }

        String normalizedEmail = normalizeEmail(email);
        if (accountDAO.emailExistsForOtherAccount(
                normalizedEmail, role, accountId)) {
            return AuthResult.failure(
                    "An account with this email address already exists.");
        }
        if ("Admin".equals(role)) {
            admin account = new admin();
            account.setAdminId(accountId);
            account.setFullName(fullName.trim());
            account.setPhone(phone.trim());
            account.setEmail(normalizedEmail);
            account.setAccountStatus(status);
            if (accountDAO.updateAdminDetails(account)) {
                return AuthResult.success(
                        "Admin account updated successfully.");
            }
        } else {
            marketer account = new marketer();
            account.setMarketerId(accountId);
            account.setFullName(fullName.trim());
            account.setPhone(phone.trim());
            account.setEmail(normalizedEmail);
            account.setAccountStatus(status);
            if (accountDAO.updateMarketerDetails(account)) {
                return AuthResult.success(
                        "Marketer account updated successfully.");
            }
        }
        return AuthResult.failure(
                "The account could not be updated.");
    }

    private void loadManagedAccounts(HttpServletRequest request) {
        List<admin> admins = accountDAO.findAllAdmins();
        List<customer> customers = accountDAO.findAllCustomers();
        List<marketer> marketers = accountDAO.findAllMarketers();
        request.setAttribute("adminAccounts", admins);
        request.setAttribute("customerAccounts", customers);
        request.setAttribute("marketerAccounts", marketers);
    }

    private boolean isAdminSession(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session != null
                && "Admin".equals(session.getAttribute("authRole"));
    }

    private int getCurrentAdminId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        Object accountId = session == null
                ? null : session.getAttribute("authId");
        return accountId instanceof Integer
                ? (Integer) accountId : -1;
    }

    private void setAccountMessage(HttpServletRequest request,
            String message) {
        request.getSession(true).setAttribute("accountMessage", message);
    }

    private boolean isValidAccountStatus(String status) {
        return "Active".equalsIgnoreCase(status)
                || "Inactive".equalsIgnoreCase(status);
    }

    public AuthResult validateRegistration(String custName,
            String custPhoneNumber, String custAddress, String custEmail,
            String custPassword, String confirmPassword) {
        if (isBlank(custName) || custName.trim().length() < 2) {
            return AuthResult.failure(
                    "Full name must contain at least 2 characters.");
        }
        if (isBlank(custPhoneNumber)
                || !custPhoneNumber.matches(PHONE_PATTERN)) {
            return AuthResult.failure(
                    "Enter a valid phone number containing 8 to 20 digits.");
        }
        if (isBlank(custAddress)) {
            return AuthResult.failure("Address is required.");
        }
        if (isBlank(custEmail)
                || !custEmail.matches(EMAIL_PATTERN)) {
            return AuthResult.failure("Enter a valid email address.");
        }
        return validatePassword(custPassword, confirmPassword);
    }

    public AuthResult selectForgotPassword() {
        return AuthResult.success(
                "Enter the email address registered with your TIGO account.");
    }

    public AuthResult submitEmail(String custEmail) {
        if (isBlank(custEmail) || !custEmail.matches(EMAIL_PATTERN)) {
            return AuthResult.failure("Enter a valid email address.");
        }
        if (!databaseConfigured) {
            LOGGER.warning(databaseMessage);
            return AuthResult.failure(
                    "Password recovery is unavailable because the TIGO database is not configured.");
        }
        if (!accountDAO.emailExists(normalizeEmail(custEmail))) {
            return AuthResult.success(
                    "If an account exists for this email, reset instructions have been sent.");
        }
        return AuthResult.success(
                "If an account exists for this email, reset instructions have been sent.");
    }

    public AuthResult submitEmail(String custEmail, HttpSession session,
            String applicationBaseUrl) {
        AuthResult lookup = submitEmail(custEmail);
        if (!lookup.isSuccess() || session == null) {
            return lookup;
        }
        String normalizedEmail = normalizeEmail(custEmail);
        if (!accountDAO.emailExists(normalizedEmail)) {
            return lookup;
        }
        if (isBlank(mailHost) || isBlank(mailFrom)) {
            LOGGER.warning("Password reset email is not configured.");
            clearResetSession(session);
            return AuthResult.failure(
                    "Password reset email is not configured. Contact the TIGO administrator.");
        }

        byte[] tokenBytes = new byte[RESET_TOKEN_BYTES];
        secureRandom.nextBytes(tokenBytes);
        String token = Base64.getUrlEncoder().withoutPadding()
                .encodeToString(tokenBytes);
        session.setAttribute("resetEmail", normalizedEmail);
        session.setAttribute("resetTokenHash", hashResetToken(token));
        session.setAttribute("resetTokenExpiry",
                System.currentTimeMillis() + RESET_TOKEN_LIFETIME_MS);

        String resetUrl = applicationBaseUrl
                + "/LOGIN/ResetPasswordForm.jsp?resetToken="
                + token;
        try {
            sendResetEmail(normalizedEmail, resetUrl);
            return lookup;
        } catch (MessagingException ex) {
            LOGGER.log(Level.SEVERE,
                    "Password reset email could not be sent.", ex);
            session.removeAttribute("resetEmail");
            session.removeAttribute("resetTokenHash");
            session.removeAttribute("resetTokenExpiry");
            return AuthResult.failure(
                    "Password reset email could not be sent. Please try again later.");
        }
    }

    public AuthResult resetPassword(String custPassword,
            String confirmPassword) {
        return validatePassword(custPassword, confirmPassword);
    }

    public AuthResult resetPassword(String custPassword,
            String confirmPassword, String resetToken, HttpSession session) {
        AuthResult validation = validatePassword(custPassword,
                confirmPassword);
        if (!validation.isSuccess()) {
            return validation;
        }
        if (session == null || isBlank(resetToken)) {
            return AuthResult.failure(
                    "This password reset link is invalid or expired.");
        }

        Object emailValue = session.getAttribute("resetEmail");
        Object hashValue = session.getAttribute("resetTokenHash");
        Object expiryValue = session.getAttribute("resetTokenExpiry");
        if (!(emailValue instanceof String)
                || !(hashValue instanceof String)
                || !(expiryValue instanceof Long)) {
            return AuthResult.failure(
                    "This password reset link is invalid or expired.");
        }
        if (System.currentTimeMillis() > (Long) expiryValue
                || !MessageDigest.isEqual(
                        ((String) hashValue).getBytes(),
                        hashResetToken(resetToken).getBytes())) {
            clearResetSession(session);
            return AuthResult.failure(
                    "This password reset link is invalid or expired.");
        }

        String normalizedEmail = (String) emailValue;
        String passwordHash = hashPassword(custPassword);
        if (accountDAO.updateCustomerPassword(normalizedEmail,
                passwordHash)) {
            clearResetSession(session);
            return AuthResult.success(
                    "Your password was reset successfully. You can now sign in.");
        }
        clearResetSession(session);
        return AuthResult.failure(
                "The customer account could not be updated.");
    }

    public AuthResult validatePassword(String custPassword,
            String confirmPassword) {
        if (isBlank(custPassword)) {
            return AuthResult.failure("Password is required.");
        }
        if (custPassword.length() < 8 || custPassword.length() > 72) {
            return AuthResult.failure(
                    "Password must be between 8 and 72 characters.");
        }
        boolean hasUppercase = false;
        boolean hasLowercase = false;
        boolean hasDigit = false;
        for (int index = 0; index < custPassword.length(); index++) {
            char character = custPassword.charAt(index);
            hasUppercase |= Character.isUpperCase(character);
            hasLowercase |= Character.isLowerCase(character);
            hasDigit |= Character.isDigit(character);
        }
        if (!hasUppercase || !hasLowercase || !hasDigit) {
            return AuthResult.failure(
                    "Password must include uppercase, lowercase and numeric characters.");
        }
        if (!custPassword.equals(confirmPassword)) {
            return AuthResult.failure(
                    "Password and confirmation password do not match.");
        }
        return AuthResult.success("Password is valid.");
    }

    private Object findAccount(String email) {
        Object account = accountDAO.findCustomerByEmail(email);
        if (account != null) {
            return account;
        }
        account = accountDAO.findAdminByEmail(email);
        if (account != null) {
            return account;
        }
        return accountDAO.findMarketerByEmail(email);
    }

    private String getAccountRole(Object account) {
        if (account instanceof customer) {
            return "Customer";
        }
        if (account instanceof admin) {
            return "Admin";
        }
        return "Marketer";
    }

    private String getAccountPasswordHash(Object account) {
        if (account instanceof customer) {
            return ((customer) account).getPasswordHash();
        }
        if (account instanceof admin) {
            return ((admin) account).getPasswordHash();
        }
        return ((marketer) account).getPasswordHash();
    }

    private String getAccountStatus(Object account) {
        if (account instanceof customer) {
            return ((customer) account).getAccountStatus();
        }
        if (account instanceof admin) {
            return ((admin) account).getAccountStatus();
        }
        return ((marketer) account).getAccountStatus();
    }

    private String hashPassword(String password) {
        byte[] salt = new byte[16];
        secureRandom.nextBytes(salt);
        byte[] hash = derivePasswordHash(password, salt,
                PBKDF2_ITERATIONS);
        return "pbkdf2_sha1$" + PBKDF2_ITERATIONS + "$"
                + Base64.getEncoder().encodeToString(salt) + "$"
                + Base64.getEncoder().encodeToString(hash);
    }

    private boolean verifyPassword(String password, String storedHash) {
        if (isBlank(storedHash)) {
            return false;
        }
        String[] parts = storedHash.split("\\$", 4);
        if (parts.length != 4
                || !"pbkdf2_sha1".equals(parts[0])) {
            return false;
        }
        try {
            int iterations = Integer.parseInt(parts[1]);
            byte[] salt = Base64.getDecoder().decode(parts[2]);
            byte[] expected = Base64.getDecoder().decode(parts[3]);
            byte[] actual = derivePasswordHash(password, salt, iterations);
            return MessageDigest.isEqual(expected, actual);
        } catch (IllegalArgumentException ex) {
            LOGGER.log(Level.WARNING,
                    "Stored password hash has an invalid format.", ex);
            return false;
        }
    }

    private byte[] derivePasswordHash(String password, byte[] salt,
            int iterations) {
        try {
            PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), salt,
                    iterations, 160);
            SecretKeyFactory factory = SecretKeyFactory.getInstance(
                    "PBKDF2WithHmacSHA1");
            return factory.generateSecret(spec).getEncoded();
        } catch (NoSuchAlgorithmException | java.security.spec.InvalidKeySpecException ex) {
            throw new IllegalStateException(
                    "PBKDF2 password hashing is unavailable.", ex);
        }
    }

    private String hashResetToken(String token) {
        try {
            byte[] hash = MessageDigest.getInstance("SHA-256")
                    .digest(token.getBytes("UTF-8"));
            return Base64.getEncoder().encodeToString(hash);
        } catch (NoSuchAlgorithmException | java.io.UnsupportedEncodingException ex) {
            throw new IllegalStateException(
                    "Reset token hashing is unavailable.", ex);
        }
    }

    private void sendResetEmail(String email, String resetUrl)
            throws MessagingException {
        Properties properties = new Properties();
        properties.put("mail.smtp.host", mailHost);
        properties.put("mail.smtp.port",
                isBlank(mailPort) ? "587" : mailPort);
        boolean smtpAuthentication = !isBlank(mailUser)
                && !isBlank(mailPassword);
        properties.put("mail.smtp.auth",
                smtpAuthentication ? "true" : "false");
        properties.put("mail.smtp.starttls.enable", "true");

        Authenticator authenticator = smtpAuthentication
                ? new Authenticator() {
                    @Override
                    protected PasswordAuthentication getPasswordAuthentication() {
                        return new PasswordAuthentication(mailUser,
                                mailPassword);
                    }
                } : null;
        Session session = Session.getInstance(properties, authenticator);
        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(mailFrom));
        message.setRecipients(Message.RecipientType.TO,
                InternetAddress.parse(email));
        message.setSubject("TIGO password reset");
        message.setText("Use this secure link within 15 minutes to reset "
                + "your TIGO password:\n\n" + resetUrl
                + "\n\nIf you did not request this, ignore this email.");
        Transport.send(message);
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

    private void initializeMail() {
        mailHost = getSetting("tigo.mail.host", "TIGO_MAIL_HOST");
        mailPort = getSetting("tigo.mail.port", "TIGO_MAIL_PORT");
        mailUser = getSetting("tigo.mail.user", "TIGO_MAIL_USER");
        mailPassword = getSetting("tigo.mail.password",
                "TIGO_MAIL_PASSWORD");
        mailFrom = getSetting("tigo.mail.from", "TIGO_MAIL_FROM");
    }

    private String getSetting(String contextName, String environmentName) {
        String value = getServletContext().getInitParameter(contextName);
        if (isBlank(value)) {
            value = System.getenv(environmentName);
        }
        if (isBlank(value)) {
            value = System.getProperty(environmentName);
        }
        return value;
    }

    private Connection openConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    private String getOperation(HttpServletRequest request) {
        String operation = request.getParameter("operation");
        if (isBlank(operation)) {
            operation = request.getParameter("op");
        }
        return operation;
    }

    private void bootstrapAdmin(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        String expectedSecret = getSetting(
                "tigo.admin.bootstrapSecret",
                "TIGO_ADMIN_BOOTSTRAP_SECRET");
        String providedSecret = request.getHeader(
                "X-TIGO-Admin-Bootstrap-Secret");
        if (!isValidBootstrapSecret(expectedSecret, providedSecret)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Forbidden.");
            return;
        }

        AuthResult result = createInitialAdmin(
                request.getParameter("fullName"),
                request.getParameter("phone"),
                request.getParameter("email"),
                request.getParameter("password"),
                request.getParameter("confirmPassword"));
        if (!result.isSuccess()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    result.getMessage());
            return;
        }
        response.setStatus(HttpServletResponse.SC_CREATED);
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(result.getMessage());
    }

    private boolean isValidBootstrapSecret(String expectedSecret,
            String providedSecret) {
        if (isBlank(expectedSecret) || isBlank(providedSecret)) {
            return false;
        }
        byte[] expectedBytes = expectedSecret.getBytes(StandardCharsets.UTF_8);
        byte[] providedBytes = providedSecret.getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(expectedBytes, providedBytes);
    }

    private String getDashboardUrl(HttpServletRequest request, String role) {
        if ("Admin".equals(role)) {
            return request.getContextPath() + "/window/admin_window.jsp";
        }
        if ("Marketer".equals(role)) {
            return request.getContextPath() + "/window/marketer_window.jsp";
        }
        return request.getContextPath() + "/window/customer_window.jsp";
    }

    private String getApplicationBaseUrl(HttpServletRequest request) {
        StringBuilder url = new StringBuilder(request.getScheme())
                .append("://").append(request.getServerName());
        int port = request.getServerPort();
        if (!(("http".equals(request.getScheme()) && port == 80)
                || ("https".equals(request.getScheme()) && port == 443))) {
            url.append(":").append(port);
        }
        return url.append(request.getContextPath()).toString();
    }

    private void forwardAuthMessage(HttpServletRequest request,
            HttpServletResponse response, String jsp, String message)
            throws ServletException, IOException {
        request.setAttribute("authMessage", message);
        request.getRequestDispatcher(jsp).forward(request, response);
    }

    private void logout(HttpServletRequest request,
            HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect(request.getContextPath()
                + "/LOGIN/LoginForm.jsp");
    }

    private void clearResetSession(HttpSession session) {
        session.removeAttribute("resetEmail");
        session.removeAttribute("resetTokenHash");
        session.removeAttribute("resetTokenExpiry");
    }

    private void setAuthenticatedSession(HttpSession session,
            AuthResult result) {
        if (session == null) {
            return;
        }
        session.setAttribute("authRole", result.getRole());
        session.setAttribute("authUser", result.getAccount());
        session.setAttribute("authId",
                getAccountId(result.getAccount()));
        session.setAttribute("authEmail",
                getAccountEmail(result.getAccount()));
        session.setAttribute("authName",
                getAccountName(result.getAccount()));
    }

    private int getAccountId(Object account) {
        if (account instanceof customer) {
            return ((customer) account).getCustomerId();
        }
        if (account instanceof admin) {
            return ((admin) account).getAdminId();
        }
        return ((marketer) account).getMarketerId();
    }

    private String getAccountEmail(Object account) {
        if (account instanceof customer) {
            return ((customer) account).getEmail();
        }
        if (account instanceof admin) {
            return ((admin) account).getEmail();
        }
        return account instanceof marketer
                ? ((marketer) account).getEmail() : "";
    }

    private String getAccountName(Object account) {
        if (account instanceof customer) {
            return ((customer) account).getFullName();
        }
        if (account instanceof admin) {
            return ((admin) account).getFullName();
        }
        return account instanceof marketer
                ? ((marketer) account).getFullName() : "";
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ENGLISH);
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().length() == 0;
    }
}
