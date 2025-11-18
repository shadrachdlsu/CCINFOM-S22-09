package farmer;

import java.sql.*;

public class FarmerValidator {
    public static class Result {
        public final boolean valid;
        public final String error;

        public Result(boolean valid, String error) {
            this.valid = valid;
            this.error = error;
        }
    }

    public static Result validateActiveFarmer(int farmerId) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT status FROM Farmers WHERE farmerID = ?";
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, farmerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        boolean active = rs.getInt("status") == 1;
                        return active
                            ? new Result(true, null)
                            : new Result(false, "Farmer ID is inactive.");
                    } else {
                        return new Result(false, "Farmer not found.");
                    }
                }
            }
        } catch (Exception ex) {
            return new Result(false, ex.getMessage());
        }
    }
}
