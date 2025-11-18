<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    String idParam = request.getParameter("logisticID");
    Integer id = null;
    String error = null;
    boolean valid = false;

    try {
        id = Integer.parseInt(idParam != null ? idParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Logistics ID must be numeric.";
    }

    if (error == null && id != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT status FROM Logistics WHERE logisticID = ?";
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        valid = rs.getInt("status") == 1;
                        if (!valid) {
                            error = "Logistics account is inactive.";
                        }
                    } else {
                        error = "Logistics ID not found.";
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    String safeError = error != null ? error.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ") : "";
    if (valid) {
        out.print("{\"valid\":true}");
    } else {
        out.print("{\"valid\":false,\"error\":\"" + safeError + "\"}");
    }
%>
