package client;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class ClientValidator {
    public static class Result {
        public final boolean valid;
        public final String error;

        public Result(boolean valid, String error) {
            this.valid = valid;
            this.error = error;
        }
    }

    public static Result validateActiveClient(int clientId) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT status FROM Clients WHERE clientID = ?";
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, clientId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        boolean active = rs.getInt("status") == 1;
                        return active
                            ? new Result(true, null)
                            : new Result(false, "Client ID is inactive.");
                    } else {
                        return new Result(false, "Client not found.");
                    }
                }
            }
        } catch (Exception ex) {
            return new Result(false, ex.getMessage());
        }
    }
}
