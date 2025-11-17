package storage;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class readStorage {

    private static final String URL = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "p@ssword";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("MySQL JDBC Driver not found.", e);
        }
    }

    public static class StorageRecord {
        private final int id;
        private final String companyName;
        private final String contactPerson;
        private final String contactNumber;
        private final String email;
        private final String address;
        private final int status;
        private final String city;
        private final String region;

        public StorageRecord(int id,
                             String companyName,
                             String contactPerson,
                             String contactNumber,
                             String email,
                             String address,
                             int status,
                             String city,
                             String region) {
            this.id = id;
            this.companyName = companyName;
            this.contactPerson = contactPerson;
            this.contactNumber = contactNumber;
            this.email = email;
            this.address = address;
            this.status = status;
            this.city = city;
            this.region = region;
        }

        public int getId() {
            return id;
        }

        public String getCompanyName() {
            return companyName;
        }

        public String getContactPerson() {
            return contactPerson;
        }

        public String getContactNumber() {
            return contactNumber;
        }

        public String getEmail() {
            return email;
        }

        public String getAddress() {
            return address;
        }

        public int getStatus() {
            return status;
        }

        public String getCity() {
            return city;
        }

        public String getRegion() {
            return region;
        }
    }

    public List<StorageRecord> fetchStorage(String searchTerm) throws SQLException {
        String trimmed = (searchTerm != null) ? searchTerm.trim() : "";
        boolean hasFilter = !trimmed.isEmpty();

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT s.storageID, s.companyName, s.contactPerson, s.contactNumber, s.email, ");
        sql.append("s.address, s.status, ci.cityName, r.regionName ");
        sql.append("FROM storage s ");
        sql.append("INNER JOIN City ci ON s.cityID = ci.cityID ");
        sql.append("LEFT JOIN Region r ON ci.regionID = r.regionID ");
        if (hasFilter) {
            sql.append("WHERE s.companyName LIKE ? OR ci.cityName LIKE ? OR s.contactPerson LIKE ? ");
        }
        sql.append("ORDER BY s.storageID ASC");

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            if (hasFilter) {
                String pattern = "%" + trimmed + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
            }

            try (ResultSet rs = ps.executeQuery()) {
                List<StorageRecord> rows = new ArrayList<>();
                while (rs.next()) {
                    rows.add(new StorageRecord(
                        rs.getInt("storageID"),
                        rs.getString("companyName"),
                        rs.getString("contactPerson"),
                        rs.getString("contactNumber"),
                        rs.getString("email"),
                        rs.getString("address"),
                        rs.getInt("status"),
                        rs.getString("cityName"),
                        rs.getString("regionName")
                    ));
                }
                return rows;
            }
        }
    }

    public List<StorageRecord> fetchStorageSafe(String searchTerm) {
        try {
            return fetchStorage(searchTerm);
        } catch (SQLException e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }
}
