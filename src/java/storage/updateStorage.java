package storage;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class updateStorage {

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
    public int regionID;
    public int status;
    public String companyName;
    public String contactPerson;
    public String contactNumber;
    public String email;
    public String address;

    public boolean load(int id) throws SQLException {
        String sql = "SELECT s.storageID, s.cityID, s.companyName, s.contactPerson, s.contactNumber, "
                   + "s.email, s.address, s.status, ci.regionID "
                   + "FROM storage s "
                   + "INNER JOIN City ci ON s.cityID = ci.cityID "
                   + "WHERE s.storageID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    this.storageID = rs.getInt("storageID");
                    this.cityID = rs.getInt("cityID");
                    this.companyName = rs.getString("companyName");
                    this.contactPerson = rs.getString("contactPerson");
                    this.contactNumber = rs.getString("contactNumber");
                    this.email = rs.getString("email");
                    this.address = rs.getString("address");
                    this.status = rs.getInt("status");
                    this.regionID = rs.getInt("regionID");
                    return true;
                }
            }
        }

        return false;
    }

    public int update() throws SQLException {
        String sql = "UPDATE storage SET cityID = ?, companyName = ?, contactPerson = ?, contactNumber = ?, "
                   + "email = ?, address = ?, status = ? WHERE storageID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, this.cityID);
            ps.setString(2, this.companyName);
            ps.setString(3, this.contactPerson);
            ps.setString(4, this.contactNumber);
            ps.setString(5, this.email);
            ps.setString(6, this.address);
            ps.setInt(7, this.status);
            ps.setInt(8, this.storageID);

            return ps.executeUpdate();
        }
    }
}
