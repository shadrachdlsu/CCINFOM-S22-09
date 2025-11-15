package farmer;

import java.util.*;
import java.sql.*;

public class addfarmer {
    

    public int farmerID;
    public int cityID;              
    public String name;             
    public String contactNumber;    
    public String email;
    public String address;
    public String status;
    
    // Default Constructor (now empty and correct)
    public addfarmer() {}


    // ------------------------------------------------------------------
    // The corrected method for database interaction
    // ------------------------------------------------------------------
    public int register_farmer() {
        Connection conn = null; // Declare outside try for use in finally
        int rowsAffected = 0;
        
        try {
            // Database Connection Details
            String url = "jdbc:mysql://localhost:3306/project?useTimezone=true&serverTimezone=UTC";
            String user = "root";       // <-- Your MySQL Username
            String password = "p@ssword"; // <-- Your Password

            // 1. Establish Connection
           
            
            conn = DriverManager.getConnection(url, user, password);
            System.out.println("Connection Successful");
            

            // 2. Define and Prepare the INSERT Statement
            String sql = "INSERT INTO Farmer (cityID, name, contactNumber, email, address, status) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement pstmt = conn.prepareStatement(sql);

            // 3. Set the values for the 6 placeholders (?)
            pstmt.setInt(1, this.cityID);
            pstmt.setString(2, this.name);
            pstmt.setString(3, this.contactNumber);
            pstmt.setString(4, this.email);
            pstmt.setString(5, this.address);
            
            this.status = "Active";
            pstmt.setString(6, this.status);

            // 4. Execute the update
            rowsAffected = pstmt.executeUpdate();
            
            pstmt.close();
            
            return rowsAffected; // Return the number of rows inserted

        } catch (SQLException e) {
            // FIX 3: Catch SQLException and print a useful error message
            System.err.println("SQL Error: " + e.getMessage());
            return 0;
        } catch (Exception e) {
            System.err.println("General Error: " + e.getMessage());
            return 0;
        } finally {
            // FIX 4: Ensure the connection is always closed
            try {
                if (conn != null) {
                    conn.close();
                }
            } catch (SQLException ex) {
                System.err.println("Error closing connection: " + ex.getMessage());
            }
        }
    }
}
