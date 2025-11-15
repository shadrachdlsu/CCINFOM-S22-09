package storage;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class addStorage {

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

    public int storageID;
    public int cityID;
    public String companyName;
    public String contactPerson;
    public String contactNumber;
    public String email;
    public String address;
    public int status = 1;

    public addStorage() {}

    public int register_storage() {
        String sql = "INSERT INTO storage (cityID, companyName, contactPerson, contactNumber, email, address, status) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, this.cityID);
            pstmt.setString(2, this.companyName);
            pstmt.setString(3, this.contactPerson);
            pstmt.setString(4, this.contactNumber);
            pstmt.setString(5, this.email);
            pstmt.setString(6, this.address);
            pstmt.setInt(7, this.status);

            return pstmt.executeUpdate();
        } catch (SQLException e) {
            System.err.println("SQL Error: " + e.getMessage());
            return 0;
        }
    }
}
