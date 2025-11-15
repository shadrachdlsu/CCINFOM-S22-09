package logistics;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class updateLogistics {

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
    public int regionID;
    public int vehicleTypeID;
    public int status;
    public String licensePlate;
    public String contactPerson;
    public String contactNumber;
    public String email;
    public String address;

    public boolean load(int id) throws SQLException {
        String sql = "SELECT l.logisticID, l.cityID, l.vehicleTypeID, l.licenseplate, "
                   + "l.contactPerson, l.contactNumber, l.email, l.address, l.status, "
                   + "ci.regionID "
                   + "FROM Logistics l "
                   + "INNER JOIN City ci ON l.cityID = ci.cityID "
                   + "WHERE l.logisticID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    this.logisticID = rs.getInt("logisticID");
                    this.cityID = rs.getInt("cityID");
                    this.vehicleTypeID = rs.getInt("vehicleTypeID");
                    this.licensePlate = rs.getString("licenseplate");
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
        String sql = "UPDATE Logistics SET cityID = ?, vehicleTypeID = ?, licenseplate = ?, "
                   + "contactPerson = ?, contactNumber = ?, email = ?, address = ?, status = ? "
                   + "WHERE logisticID = ?";

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, this.cityID);
            ps.setInt(2, this.vehicleTypeID);
            ps.setString(3, this.licensePlate);
            ps.setString(4, this.contactPerson);
            ps.setString(5, this.contactNumber);
            ps.setString(6, this.email);
            ps.setString(7, this.address);
            ps.setInt(8, this.status);
            ps.setInt(9, this.logisticID);

            return ps.executeUpdate();
        }
    }
}
