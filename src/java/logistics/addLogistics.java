package logistics;

import java.sql.*;
import java.util.*;

public class addLogistics {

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

    public int logisticID;
    public int cityID;
    public int vehicleTypeID;
    public String licensePlate;
    public String contactPerson;
    public String contactNumber;
    public String email;
    public String address;
    public int status = 1;

    public addLogistics() {}

    public int register_logistics() {
        String sql = "INSERT INTO Logistics (cityID, vehicleTypeID, licenseplate, contactPerson, "
                   + "contactNumber, email, address, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, this.cityID);
            pstmt.setInt(2, this.vehicleTypeID);
            pstmt.setString(3, this.licensePlate);
            pstmt.setString(4, this.contactPerson);
            pstmt.setString(5, this.contactNumber);
            pstmt.setString(6, this.email);
            pstmt.setString(7, this.address);
            pstmt.setInt(8, this.status);

            return pstmt.executeUpdate();
        } catch (SQLException e) {
            System.err.println("SQL Error: " + e.getMessage());
            return 0;
        }
    }
}
