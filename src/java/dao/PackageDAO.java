package dao;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import person.bean.packageInfo;
import util.DBConnection;

public class PackageDAO {

    private static final Object PACKAGE_ID_LOCK = new Object();
    private static final String SELECT_COLUMNS =
            "PACKAGE_ID, PACKAGE_NAME, PACKAGE_TYPE, TRIP_LOCATION, "
            + "DESCRIPTION, AVAILABILITY_START, AVAILABILITY_END, "
            + "DURATION_DAYS, DURATION_NIGHTS, PRICE_PER_PAX, CAPACITY, "
            + "MEAL_OPTION, IMAGE_URL, PACKAGE_STATUS, "
            + "CREATED_BY_ADMIN_ID, CREATED_BY_MARKETER_ID, "
            + "CREATED_AT, UPDATED_AT";
    private static final String ACTIVE_PACKAGE_FILTER =
            "(PACKAGE_STATUS IS NULL OR PACKAGE_STATUS <> 'Removed')";

    public int addPackage(packageInfo packageData, String role, int creatorId)
            throws SQLException {
        if (packageData == null) {
            throw new IllegalArgumentException("Package details are required.");
        }
        if (!"Admin".equals(role) && !"Marketer".equals(role)) {
            throw new IllegalArgumentException(
                    "Only Admin and Marketer accounts can manage packages.");
        }
        if (creatorId <= 0) {
            throw new IllegalArgumentException(
                    "The authenticated creator ID is invalid.");
        }

        packageData.setCreatedByAdminId(
                "Admin".equals(role) ? Integer.valueOf(creatorId) : null);
        packageData.setCreatedByMarketerId(
                "Marketer".equals(role) ? Integer.valueOf(creatorId) : null);

        synchronized (PACKAGE_ID_LOCK) {
            try (Connection connection = DBConnection.getConnection()) {
                connection.setAutoCommit(false);
                try {
                    int nextId = getNextPackageId(connection);
                    String sql = "INSERT INTO APP.PACKAGE "
                            + "(PACKAGE_ID, PACKAGE_NAME, PACKAGE_TYPE, "
                            + "TRIP_LOCATION, DESCRIPTION, AVAILABILITY_START, "
                            + "AVAILABILITY_END, DURATION_DAYS, "
                            + "DURATION_NIGHTS, PRICE_PER_PAX, CAPACITY, "
                            + "MEAL_OPTION, IMAGE_URL, PACKAGE_STATUS, "
                            + "CREATED_BY_ADMIN_ID, CREATED_BY_MARKETER_ID, "
                            + "CREATED_AT, UPDATED_AT) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, "
                            + "?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)";
                    try (PreparedStatement statement =
                            connection.prepareStatement(sql)) {
                        statement.setInt(1, nextId);
                        int creatorIndex =
                                bindPackageFields(statement, packageData, 2);
                        setNullableInteger(statement, creatorIndex++,
                                packageData.getCreatedByAdminId());
                        setNullableInteger(statement, creatorIndex,
                                packageData.getCreatedByMarketerId());
                        if (statement.executeUpdate() != 1) {
                            throw new SQLException(
                                    "The package record was not inserted.");
                        }
                    }
                    connection.commit();
                    packageData.setPackageId(nextId);
                    return nextId;
                } catch (SQLException ex) {
                    try {
                        connection.rollback();
                    } catch (SQLException rollbackException) {
                        ex.addSuppressed(rollbackException);
                    }
                    throw ex;
                }
            }
        }
    }

    public List<packageInfo> getAllPackages() throws SQLException {
        return getAllPackages(null);
    }

    public List<packageInfo> getAllPackages(String search)
            throws SQLException {
        String normalizedSearch = search == null ? "" : search.trim();
        StringBuilder sql = new StringBuilder("SELECT ")
                .append(SELECT_COLUMNS)
                .append(" FROM APP.PACKAGE WHERE ")
                .append(ACTIVE_PACKAGE_FILTER);
        if (!normalizedSearch.isEmpty()) {
            sql.append(" AND (UPPER(PACKAGE_NAME) LIKE ? ")
                    .append("OR UPPER(TRIP_LOCATION) LIKE ?)");
        }
        sql.append(" ORDER BY PACKAGE_ID");

        List<packageInfo> packages = new ArrayList<packageInfo>();
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql.toString())) {
            if (!normalizedSearch.isEmpty()) {
                String pattern = "%"
                        + normalizedSearch.toUpperCase(Locale.ROOT) + "%";
                statement.setString(1, pattern);
                statement.setString(2, pattern);
            }
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    packages.add(readPackage(result));
                }
            }
        }
        return packages;
    }

    public List<packageInfo> getAvailablePackages() throws SQLException {
        String sql = "SELECT " + SELECT_COLUMNS + " FROM APP.PACKAGE "
                + "WHERE UPPER(TRIM(PACKAGE_STATUS)) = ? "
                + "ORDER BY PACKAGE_ID";
        List<packageInfo> packages = new ArrayList<packageInfo>();
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setString(1, "LIVE");
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    packages.add(readPackage(result));
                }
            }
        }
        return packages;
    }

    public packageInfo getPackageById(int packageId) throws SQLException {
        String sql = "SELECT " + SELECT_COLUMNS + " FROM APP.PACKAGE "
                + "WHERE PACKAGE_ID=? AND " + ACTIVE_PACKAGE_FILTER;
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setInt(1, packageId);
            try (ResultSet result = statement.executeQuery()) {
                return result.next() ? readPackage(result) : null;
            }
        }
    }

    public boolean updatePackage(packageInfo packageData)
            throws SQLException {
        if (packageData == null) {
            throw new IllegalArgumentException("Package details are required.");
        }
        String sql = "UPDATE APP.PACKAGE SET PACKAGE_NAME=?, PACKAGE_TYPE=?, "
                + "TRIP_LOCATION=?, DESCRIPTION=?, AVAILABILITY_START=?, "
                + "AVAILABILITY_END=?, DURATION_DAYS=?, DURATION_NIGHTS=?, "
                + "PRICE_PER_PAX=?, CAPACITY=?, MEAL_OPTION=?, IMAGE_URL=?, "
                + "PACKAGE_STATUS=?, UPDATED_AT=CURRENT_TIMESTAMP "
                + "WHERE PACKAGE_ID=? AND " + ACTIVE_PACKAGE_FILTER;
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            int packageIdIndex = bindPackageFields(statement, packageData, 1);
            statement.setInt(packageIdIndex, packageData.getPackageId());
            return statement.executeUpdate() == 1;
        }
    }

    public boolean removePackage(int packageId) throws SQLException {
        String sql = "UPDATE APP.PACKAGE SET PACKAGE_STATUS='Removed', "
                + "UPDATED_AT=CURRENT_TIMESTAMP WHERE PACKAGE_ID=? AND "
                + ACTIVE_PACKAGE_FILTER;
        try (Connection connection = DBConnection.getConnection();
                PreparedStatement statement =
                        connection.prepareStatement(sql)) {
            statement.setInt(1, packageId);
            return statement.executeUpdate() == 1;
        }
    }

    private int getNextPackageId(Connection connection) throws SQLException {
        String sql = "SELECT COALESCE(MAX(PACKAGE_ID), 0) AS MAX_ID "
                + "FROM APP.PACKAGE";
        try (PreparedStatement statement = connection.prepareStatement(sql);
                ResultSet result = statement.executeQuery()) {
            if (!result.next()) {
                throw new SQLException("Unable to allocate a package ID.");
            }
            long nextId = result.getLong("MAX_ID") + 1L;
            if (nextId > Integer.MAX_VALUE) {
                throw new SQLException("The package ID range is exhausted.",
                        "22003");
            }
            return (int) nextId;
        }
    }

    private int bindPackageFields(PreparedStatement statement,
            packageInfo packageData, int index) throws SQLException {
        statement.setString(index++, packageData.getPackageName());
        statement.setString(index++, packageData.getPackageType());
        statement.setString(index++, packageData.getTripLocation());
        statement.setString(index++, packageData.getDescription());
        statement.setDate(index++, packageData.getAvailabilityStart());
        statement.setDate(index++, packageData.getAvailabilityEnd());
        setNullableSmallint(statement, index++, packageData.getDurationDays());
        setNullableSmallint(statement, index++, packageData.getDurationNights());
        if (packageData.getPricePerPax() == null) {
            statement.setNull(index++, Types.DECIMAL);
        } else {
            statement.setBigDecimal(index++, packageData.getPricePerPax());
        }
        setNullableInteger(statement, index++, packageData.getCapacity());
        statement.setString(index++, packageData.getMealOption());
        statement.setString(index++, packageData.getImageUrl());
        statement.setString(index++, packageData.getPackageStatus());
        return index;
    }

    private void setNullableInteger(PreparedStatement statement, int index,
            Integer value) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.INTEGER);
        } else {
            statement.setInt(index, value.intValue());
        }
    }

    private void setNullableSmallint(PreparedStatement statement, int index,
            Short value) throws SQLException {
        if (value == null) {
            statement.setNull(index, Types.SMALLINT);
        } else {
            statement.setShort(index, value.shortValue());
        }
    }

    private packageInfo readPackage(ResultSet result) throws SQLException {
        packageInfo packageData = new packageInfo();
        packageData.setPackageId(result.getInt("PACKAGE_ID"));
        packageData.setPackageName(result.getString("PACKAGE_NAME"));
        packageData.setPackageType(result.getString("PACKAGE_TYPE"));
        packageData.setTripLocation(result.getString("TRIP_LOCATION"));
        packageData.setDescription(result.getString("DESCRIPTION"));
        packageData.setAvailabilityStart(
                result.getDate("AVAILABILITY_START"));
        packageData.setAvailabilityEnd(result.getDate("AVAILABILITY_END"));
        short durationDays = result.getShort("DURATION_DAYS");
        packageData.setDurationDays(result.wasNull()
                ? null : Short.valueOf(durationDays));
        short durationNights = result.getShort("DURATION_NIGHTS");
        packageData.setDurationNights(result.wasNull()
                ? null : Short.valueOf(durationNights));
        packageData.setPricePerPax(result.getBigDecimal("PRICE_PER_PAX"));
        int capacity = result.getInt("CAPACITY");
        packageData.setCapacity(
                result.wasNull() ? null : Integer.valueOf(capacity));
        packageData.setMealOption(result.getString("MEAL_OPTION"));
        packageData.setImageUrl(result.getString("IMAGE_URL"));
        packageData.setPackageStatus(result.getString("PACKAGE_STATUS"));
        int adminId = result.getInt("CREATED_BY_ADMIN_ID");
        packageData.setCreatedByAdminId(
                result.wasNull() ? null : Integer.valueOf(adminId));
        int marketerId = result.getInt("CREATED_BY_MARKETER_ID");
        packageData.setCreatedByMarketerId(
                result.wasNull() ? null : Integer.valueOf(marketerId));
        packageData.setCreatedAt(result.getTimestamp("CREATED_AT"));
        packageData.setUpdatedAt(result.getTimestamp("UPDATED_AT"));
        return packageData;
    }
}
