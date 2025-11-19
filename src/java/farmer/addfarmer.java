package farmer;

import java.sql.*;

public class addFarmer {

    public int farmerID;      // auto-increment in DB
    public int cityID;
    public String name;
    public String contactNumber;
    public String email;
    public String address;
    public int status = 1;

    public addFarmer() {}

    public int register_farmer() {
        Connection conn = null;
        int rowsAffected = 0;

        try {
            String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
            String user = "root";
            String password = "p@ssword";

            conn = DriverManager.getConnection(url, user, password);
            System.out.println("Connection Successful");


            String sql = "INSERT INTO Farmers (cityID, name, contactNumber, email, address, status) " +
                         "VALUES (?, ?, ?, ?, ?, ?)";

            PreparedStatement pstmt = conn.prepareStatement(sql);

            pstmt.setInt(1, this.cityID);
            pstmt.setString(2, this.name);
            pstmt.setString(3, this.contactNumber);
            pstmt.setString(4, this.email);
            pstmt.setString(5, this.address);
            pstmt.setInt(6, this.status);

            rowsAffected = pstmt.executeUpdate();
            pstmt.close();

            return rowsAffected;
        } catch (SQLException e) {
            System.err.println("SQL Error: " + e.getMessage());
            return 0;
        } catch (Exception e) {
            System.err.println("General Error: " + e.getMessage());
            return 0;
        } finally {
            try {
                if (conn != null) conn.close();
            } catch (SQLException ex) {
                System.err.println("Error closing connection: " + ex.getMessage());
            }
        }
    }
}
