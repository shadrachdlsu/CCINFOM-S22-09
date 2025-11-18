package farmer;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class updateFarmer {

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

    public int farmerID;
    public int farmerTypeID;
    public int cityID;
    public int regionID;
    public int status;
    public String name;
    public String contactNumber;
    public String email;
    public String address;

    public boolean load(int id) throws SQLException {
        String sql = "SELECT c.farmerID, c.farmerTypeID, c.cityID, c.name, c.contactNumber, c.email, c.address, "
                   + "c.status, ci.regionID "
                   + "FROM Farmers c "
                   + "INNER JOIN City ci ON c.cityID = ci.cityID "
                   + "WHERE c.farmerID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    this.farmerID = rs.getInt("farmerID");
                    this.farmerTypeID = rs.getInt("farmerTypeID");
                    this.cityID = rs.getInt("cityID");
                    this.regionID = rs.getInt("regionID");
                    this.name = rs.getString("name");
                    this.contactNumber = rs.getString("contactNumber");
                    this.email = rs.getString("email");
                    this.address = rs.getString("address");
                    this.status = rs.getInt("status");
                    return true;
                }
            }
        }

        return false;
    }

    public int update() throws SQLException {
        String sql = "UPDATE Farmers SET farmerTypeID = ?, cityID = ?, name = ?, "
                   + "contactNumber = ?, email = ?, address = ?, status = ? "
                   + "WHERE farmerID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, this.farmerTypeID);
            ps.setInt(2, this.cityID);
            ps.setString(3, this.name);
            ps.setString(4, this.contactNumber);
            ps.setString(5, this.email);
            ps.setString(6, this.address);
            ps.setInt(7, this.status);
            ps.setInt(8, this.farmerID);

            return ps.executeUpdate();
        }
    }
}
