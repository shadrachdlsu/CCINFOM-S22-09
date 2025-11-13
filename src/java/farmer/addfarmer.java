package farmer;

import java.util.*;
import java.sql.*;

public class addfarmer {
    
    // NOTE: The name field in the class should be 'name' for consistency 
    // with the database, not 'farmerName'.
    public int farmerID;
    public int cityID;              
    public String name;             // Changed from farmerName
    public String contactNumber;    
    public String email;
    public String address;
    public String status;
    
    // Default Constructor (now empty and correct)
    public addfarmer() {}

    // ------------------------------------------------------------------
    // 🛑 The main method must be outside the constructor!
    // This method is for testing the database insert functionality.
    // ------------------------------------------------------------------
    public static void main(String[] args) {
        
        // 1. Create an instance of the addfarmer class
        addfarmer newFarmer = new addfarmer();

        // 2. Set the data you want to insert
        newFarmer.cityID = 1;      // Ensure cityID 1 exists in your City table
        newFarmer.name = "Test Farmer"; // Use the 'name' field
        newFarmer.contactNumber = "09123456789";
        newFarmer.email = "test@farm.com";
        newFarmer.address = "123 Test Street";

        // 3. Call the registration method
        int result = newFarmer.register_farmer();

        if (result > 0) {
            System.out.println("Farmer registered successfully!");
        } else {
            System.out.println("Farmer registration failed.");
        }
    }
    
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
            
            // ------------------------------------------------------------------------
            // 🛑 FIX 1 & 2: Delete manual ID calculation block (MAX+1)
            // It is unsafe and unnecessary since farmerID is AUTO_INCREMENT.
            // ------------------------------------------------------------------------
            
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
