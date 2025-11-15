package logistics;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class readLogistics {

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

    public static class LogisticsRecord {
        private final int id;
        private final String licensePlate;
        private final String contactPerson;
        private final String contactNumber;
        private final String email;
        private final String address;
        private final int status;
        private final String city;
        private final String region;
        private final String vehicleType;

        public LogisticsRecord(int id,
                               String licensePlate,
                               String contactPerson,
                               String contactNumber,
                               String email,
                               String address,
                               int status,
                               String city,
                               String region,
                               String vehicleType) {
            this.id = id;
            this.licensePlate = licensePlate;
            this.contactPerson = contactPerson;
            this.contactNumber = contactNumber;
            this.email = email;
            this.address = address;
            this.status = status;
            this.city = city;
            this.region = region;
            this.vehicleType = vehicleType;
        }

        public int getId() {
            return id;
        }

        public String getLicensePlate() {
            return licensePlate;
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

        public String getVehicleType() {
            return vehicleType;
        }
    }

    public List<LogisticsRecord> fetchLogistics(String searchTerm) throws SQLException {
        String trimmed = (searchTerm != null) ? searchTerm.trim() : "";
        boolean hasFilter = !trimmed.isEmpty();

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT l.logisticID, l.licenseplate, l.contactPerson, l.contactNumber, l.email, ");
        sql.append("l.address, l.status, ci.cityName, r.regionName, vt.vehicleTypeName ");
        sql.append("FROM Logistics l ");
        sql.append("INNER JOIN City ci ON l.cityID = ci.cityID ");
        sql.append("LEFT JOIN Region r ON ci.regionID = r.regionID ");
        sql.append("INNER JOIN VehicleTypes vt ON l.vehicleTypeID = vt.vehicleTypeID ");
        if (hasFilter) {
            sql.append("WHERE l.licenseplate LIKE ? OR ci.cityName LIKE ? OR vt.vehicleTypeName LIKE ? ");
            sql.append("OR l.contactPerson LIKE ? ");
        }
        sql.append("ORDER BY l.logisticID ASC");

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            if (hasFilter) {
                String pattern = "%" + trimmed + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
                ps.setString(4, pattern);
            }

            try (ResultSet rs = ps.executeQuery()) {
                List<LogisticsRecord> rows = new ArrayList<>();
                while (rs.next()) {
                    rows.add(new LogisticsRecord(
                        rs.getInt("logisticID"),
                        rs.getString("licenseplate"),
                        rs.getString("contactPerson"),
                        rs.getString("contactNumber"),
                        rs.getString("email"),
                        rs.getString("address"),
                        rs.getInt("status"),
                        rs.getString("cityName"),
                        rs.getString("regionName"),
                        rs.getString("vehicleTypeName")
                    ));
                }
                return rows;
            }
        }
    }

    public List<LogisticsRecord> fetchLogisticsSafe(String searchTerm) {
        try {
            return fetchLogistics(searchTerm);
        } catch (SQLException e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }
}
