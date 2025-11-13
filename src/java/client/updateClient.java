package client;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class updateClient {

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

    public int clientID;
    public int clientTypeID;
    public int cityID;
    public int regionID;
    public int isActive;
    public String name;
    public String contactNumber;
    public String email;
    public String address;

    public boolean load(int id) throws SQLException {
        String sql = "SELECT c.clientID, c.clientTypeID, c.cityID, c.name, c.contactNumber, c.email, c.address, "
                   + "c.isActive, ci.regionID "
                   + "FROM Clients c "
                   + "INNER JOIN City ci ON c.cityID = ci.cityID "
                   + "WHERE c.clientID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    this.clientID = rs.getInt("clientID");
                    this.clientTypeID = rs.getInt("clientTypeID");
                    this.cityID = rs.getInt("cityID");
                    this.regionID = rs.getInt("regionID");
                    this.name = rs.getString("name");
                    this.contactNumber = rs.getString("contactNumber");
                    this.email = rs.getString("email");
                    this.address = rs.getString("address");
                    this.isActive = rs.getInt("isActive");
                    return true;
                }
            }
        }

        return false;
    }

    public int update() throws SQLException {
        String sql = "UPDATE Clients SET clientTypeID = ?, cityID = ?, name = ?, "
                   + "contactNumber = ?, email = ?, address = ?, isActive = ? "
                   + "WHERE clientID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, this.clientTypeID);
            ps.setInt(2, this.cityID);
            ps.setString(3, this.name);
            ps.setString(4, this.contactNumber);
            ps.setString(5, this.email);
            ps.setString(6, this.address);
            ps.setInt(7, this.isActive);
            ps.setInt(8, this.clientID);

            return ps.executeUpdate();
        }
    }
}
