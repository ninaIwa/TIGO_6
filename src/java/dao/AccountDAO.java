package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import person.bean.admin;
import person.bean.customer;
import person.bean.marketer;
import util.DBConnection;

public class AccountDAO {
    private static final Logger LOGGER =
            Logger.getLogger(AccountDAO.class.getName());
    private static final Object ADMIN_REGISTRATION_LOCK =
            new Object();
    private static final Object MARKETER_REGISTRATION_LOCK =
            new Object();

    public boolean emailExists(String email) {
        String sql = "SELECT 1 FROM APP.CUSTOMER WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet result = statement.executeQuery()) {
                return result.next();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Customer email lookup failed.", ex);
            return false;
        }
    }

    public boolean emailExistsAcrossAccounts(String email) {
        String sql = "SELECT 1 FROM APP.CUSTOMER WHERE EMAIL=? "
                + "UNION ALL SELECT 1 FROM APP.ADMIN WHERE EMAIL=? "
                + "UNION ALL SELECT 1 FROM APP.MARKETER WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, email);
            statement.setString(2, email);
            statement.setString(3, email);
            try (ResultSet result = statement.executeQuery()) {
                return result.next();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Cross-account email lookup failed.", ex);
            return true;
        }
    }

    public boolean emailExistsForOtherAccount(String email, String role,
            int accountId) {
        String customerSql =
                "SELECT 1 FROM APP.CUSTOMER WHERE EMAIL=?";
        String adminSql =
                "SELECT 1 FROM APP.ADMIN WHERE EMAIL=? AND ADMIN_ID<>?";
        String marketerSql =
                "SELECT 1 FROM APP.MARKETER WHERE EMAIL=? "
                + "AND MARKETER_ID<>?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement customerStatement =
                        connection.prepareStatement(customerSql);
                PreparedStatement adminStatement =
                        connection.prepareStatement(adminSql);
                PreparedStatement marketerStatement =
                        connection.prepareStatement(marketerSql)) {
            customerStatement.setString(1, email);
            adminStatement.setString(1, email);
            adminStatement.setInt(2, accountId);
            marketerStatement.setString(1, email);
            marketerStatement.setInt(2, accountId);
            try (ResultSet customerResult =
                    customerStatement.executeQuery()) {
                if (customerResult.next()) {
                    return true;
                }
            }
            if ("Admin".equals(role)) {
                adminStatement.setInt(2, accountId);
                try (ResultSet adminResult =
                        adminStatement.executeQuery()) {
                    if (adminResult.next()) {
                        return true;
                    }
                }
            } else {
                String allAdminsSql =
                        "SELECT 1 FROM APP.ADMIN WHERE EMAIL=?";
                try (PreparedStatement allAdminsStatement =
                        connection.prepareStatement(allAdminsSql)) {
                    allAdminsStatement.setString(1, email);
                    try (ResultSet adminResult =
                            allAdminsStatement.executeQuery()) {
                        if (adminResult.next()) {
                            return true;
                        }
                    }
                }
            }
            if ("Marketer".equals(role)) {
                marketerStatement.setInt(2, accountId);
                try (ResultSet marketerResult =
                        marketerStatement.executeQuery()) {
                    if (marketerResult.next()) {
                        return true;
                    }
                }
            } else {
                String allMarketersSql =
                        "SELECT 1 FROM APP.MARKETER WHERE EMAIL=?";
                try (PreparedStatement allMarketersStatement =
                        connection.prepareStatement(allMarketersSql)) {
                    allMarketersStatement.setString(1, email);
                    try (ResultSet marketerResult =
                            allMarketersStatement.executeQuery()) {
                        if (marketerResult.next()) {
                            return true;
                        }
                    }
                }
            }
            return false;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Other-account email lookup failed.", ex);
            return true;
        }
    }

    public boolean registerCustomer(customer customer) {
        String nextIdSql =
                "SELECT COALESCE(MAX(CUSTOMER_ID), 0) + 1 AS NEXT_ID "
                + "FROM APP.CUSTOMER";
        String sql = "INSERT INTO APP.CUSTOMER "
                + "(CUSTOMER_ID, CUSTOMER_CODE, FULL_NAME, PHONE, ADDRESS, "
                + "EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, CURRENT_DATE)";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement nextIdStatement =
                        connection.prepareStatement(nextIdSql);
                ResultSet nextIdResult =
                        nextIdStatement.executeQuery();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            if (!nextIdResult.next()) {
                return false;
            }
            int nextId = nextIdResult.getInt("NEXT_ID");
            customer.setCustomerId(nextId);
            statement.setInt(1, nextId);
            statement.setString(2, customer.getCustomerCode());
            statement.setString(3, customer.getFullName());
            statement.setString(4, customer.getPhone());
            statement.setString(5, customer.getAddress());
            statement.setString(6, customer.getEmail());
            statement.setString(7, customer.getPasswordHash());
            statement.setString(8, customer.getAccountStatus());
            return statement.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Customer registration failed.", ex);
            return false;
        }
    }

    public boolean registerAdmin(admin admin) {
        synchronized (ADMIN_REGISTRATION_LOCK) {
            if (adminExists()) {
                return false;
            }
            return insertAdmin(admin);
        }
    }

    public boolean registerAdditionalAdmin(admin admin) {
        synchronized (ADMIN_REGISTRATION_LOCK) {
            return insertAdmin(admin);
        }
    }

    public boolean registerMarketer(marketer marketer) {
        synchronized (MARKETER_REGISTRATION_LOCK) {
            if (emailExistsAcrossAccounts(marketer.getEmail())) {
                return false;
            }
            String nextIdSql =
                    "SELECT COALESCE(MAX(MARKETER_ID), 0) + 1 AS NEXT_ID "
                    + "FROM APP.MARKETER";
            String sql = "INSERT INTO APP.MARKETER "
                    + "(MARKETER_ID, FULL_NAME, PHONE, EMAIL, "
                    + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE) "
                    + "VALUES (?, ?, ?, ?, ?, ?, CURRENT_DATE)";
            try (Connection connection = DBConnection.getConnection();
                    PreparedStatement nextIdStatement =
                            connection.prepareStatement(nextIdSql);
                    ResultSet nextIdResult =
                            nextIdStatement.executeQuery();
                    PreparedStatement statement =
                            connection.prepareStatement(sql)) {
                if (!nextIdResult.next()) {
                    return false;
                }
                int nextId = nextIdResult.getInt("NEXT_ID");
                marketer.setMarketerId(nextId);
                statement.setInt(1, nextId);
                statement.setString(2, marketer.getFullName());
                statement.setString(3, marketer.getPhone());
                statement.setString(4, marketer.getEmail());
                statement.setString(5, marketer.getPasswordHash());
                statement.setString(6, marketer.getAccountStatus());
                return statement.executeUpdate() == 1;
            } catch (SQLException ex) {
                LOGGER.log(Level.SEVERE,
                        "Marketer registration failed.", ex);
                return false;
            }
        }
    }

    private boolean adminExists() {
        String sql = "SELECT 1 FROM APP.ADMIN";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {
            return result.next();
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin existence lookup failed.", ex);
            return true;
        }
    }

    private boolean insertAdmin(admin admin) {
        if (emailExistsAcrossAccounts(admin.getEmail())
                || adminCodeExists(admin.getAdminCode())) {
            return false;
        }
        String nextIdSql =
                "SELECT COALESCE(MAX(ADMIN_ID), 0) + 1 AS NEXT_ID "
                + "FROM APP.ADMIN";
        String sql = "INSERT INTO APP.ADMIN "
                + "(ADMIN_ID, ADMIN_CODE, FULL_NAME, PHONE, EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_DATE)";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement nextIdStatement =
                        connection.prepareStatement(nextIdSql);
                ResultSet nextIdResult =
                        nextIdStatement.executeQuery();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            if (!nextIdResult.next()) {
                return false;
            }
            int nextId = nextIdResult.getInt("NEXT_ID");
            admin.setAdminId(nextId);
            statement.setInt(1, nextId);
            statement.setString(2, admin.getAdminCode());
            statement.setString(3, admin.getFullName());
            statement.setString(4, admin.getPhone());
            statement.setString(5, admin.getEmail());
            statement.setString(6, admin.getPasswordHash());
            statement.setString(7, admin.getAccountStatus());
            return statement.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin registration failed.", ex);
            return false;
        }
    }

    private boolean adminCodeExists(String adminCode) {
        String sql = "SELECT 1 FROM APP.ADMIN WHERE ADMIN_CODE=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, adminCode);
            try (ResultSet result = statement.executeQuery()) {
                return result.next();
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin code lookup failed.", ex);
            return true;
        }
    }

    public customer findCustomerByEmail(String email) {
        String sql = "SELECT CUSTOMER_ID, CUSTOMER_CODE, FULL_NAME, PHONE, "
                + "ADDRESS, EMAIL, PASSWORD_HASH, ACCOUNT_STATUS, "
                + "REGISTRATION_DATE FROM APP.CUSTOMER WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    return null;
                }
                customer account = new customer();
                account.setCustomerId(result.getInt("CUSTOMER_ID"));
                account.setCustomerCode(result.getString("CUSTOMER_CODE"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setAddress(result.getString("ADDRESS"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(result.getString("PASSWORD_HASH"));
                account.setAccountStatus(result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                return account;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Customer account lookup failed.", ex);
            return null;
        }
    }

    public admin findAdminByEmail(String email) {
        String sql = "SELECT ADMIN_ID, ADMIN_CODE, FULL_NAME, PHONE, EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE "
                + "FROM APP.ADMIN WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    return null;
                }
                admin account = new admin();
                account.setAdminId(result.getInt("ADMIN_ID"));
                account.setAdminCode(result.getString("ADMIN_CODE"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(result.getString("PASSWORD_HASH"));
                account.setAccountStatus(result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                return account;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin account lookup failed.", ex);
            return null;
        }
    }

    public marketer findMarketerByEmail(String email) {
        String sql = "SELECT MARKETER_ID, FULL_NAME, PHONE, EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE "
                + "FROM APP.MARKETER WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, email);
            try (ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    return null;
                }
                marketer account = new marketer();
                account.setMarketerId(result.getInt("MARKETER_ID"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(result.getString("PASSWORD_HASH"));
                account.setAccountStatus(result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                return account;
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Marketer account lookup failed.", ex);
            return null;
        }
    }

    public List<admin> findAllAdmins() {
        String sql = "SELECT ADMIN_ID, ADMIN_CODE, FULL_NAME, PHONE, EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE "
                + "FROM APP.ADMIN ORDER BY ADMIN_ID";
        List<admin> accounts = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                admin account = new admin();
                account.setAdminId(result.getInt("ADMIN_ID"));
                account.setAdminCode(result.getString("ADMIN_CODE"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(result.getString("PASSWORD_HASH"));
                account.setAccountStatus(
                        result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                accounts.add(account);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin account list lookup failed.", ex);
        }
        return accounts;
    }

    public List<customer> findAllCustomers() {
        String sql = "SELECT CUSTOMER_ID, CUSTOMER_CODE, FULL_NAME, PHONE, "
                + "ADDRESS, EMAIL, PASSWORD_HASH, ACCOUNT_STATUS, "
                + "REGISTRATION_DATE FROM APP.CUSTOMER ORDER BY CUSTOMER_ID";
        List<customer> accounts = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                customer account = new customer();
                account.setCustomerId(result.getInt("CUSTOMER_ID"));
                account.setCustomerCode(
                        result.getString("CUSTOMER_CODE"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setAddress(result.getString("ADDRESS"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(
                        result.getString("PASSWORD_HASH"));
                account.setAccountStatus(
                        result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                accounts.add(account);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Customer account list lookup failed.", ex);
        }
        return accounts;
    }

    public List<marketer> findAllMarketers() {
        String sql = "SELECT MARKETER_ID, FULL_NAME, PHONE, EMAIL, "
                + "PASSWORD_HASH, ACCOUNT_STATUS, REGISTRATION_DATE "
                + "FROM APP.MARKETER ORDER BY MARKETER_ID";
        List<marketer> accounts = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {
            while (result.next()) {
                marketer account = new marketer();
                account.setMarketerId(result.getInt("MARKETER_ID"));
                account.setFullName(result.getString("FULL_NAME"));
                account.setPhone(result.getString("PHONE"));
                account.setEmail(result.getString("EMAIL"));
                account.setPasswordHash(result.getString("PASSWORD_HASH"));
                account.setAccountStatus(
                        result.getString("ACCOUNT_STATUS"));
                account.setRegistrationDate(
                        result.getDate("REGISTRATION_DATE"));
                accounts.add(account);
            }
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Marketer account list lookup failed.", ex);
        }
        return accounts;
    }

    public boolean updateAdminDetails(admin admin) {
        if (emailExistsForOtherAccount(admin.getEmail(), "Admin",
                admin.getAdminId())) {
            return false;
        }
        String sql = "UPDATE APP.ADMIN SET FULL_NAME=?, PHONE=?, EMAIL=?, "
                + "ACCOUNT_STATUS=? WHERE ADMIN_ID=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, admin.getFullName());
            statement.setString(2, admin.getPhone());
            statement.setString(3, admin.getEmail());
            statement.setString(4, admin.getAccountStatus());
            statement.setInt(5, admin.getAdminId());
            return statement.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Admin account update failed.", ex);
            return false;
        }
    }

    public boolean updateMarketerDetails(marketer marketer) {
        if (emailExistsForOtherAccount(marketer.getEmail(), "Marketer",
                marketer.getMarketerId())) {
            return false;
        }
        String sql = "UPDATE APP.MARKETER SET FULL_NAME=?, PHONE=?, EMAIL=?, "
                + "ACCOUNT_STATUS=? WHERE MARKETER_ID=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, marketer.getFullName());
            statement.setString(2, marketer.getPhone());
            statement.setString(3, marketer.getEmail());
            statement.setString(4, marketer.getAccountStatus());
            statement.setInt(5, marketer.getMarketerId());
            return statement.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Marketer account update failed.", ex);
            return false;
        }
    }

    public boolean updateCustomerPassword(String email,
            String hashedPassword) {
        String sql = "UPDATE APP.CUSTOMER SET PASSWORD_HASH=? WHERE EMAIL=?";
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, hashedPassword);
            statement.setString(2, email);
            return statement.executeUpdate() == 1;
        } catch (SQLException ex) {
            LOGGER.log(Level.SEVERE,
                    "Customer password update failed.", ex);
            return false;
        }
    }
}
