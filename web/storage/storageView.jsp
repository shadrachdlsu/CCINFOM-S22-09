<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }

    private String formatLocation(String city, String region) {
        String safeCity = (city == null) ? "" : city.trim();
        String safeRegion = (region == null) ? "" : region.trim();
        if (!safeCity.isEmpty() && !safeRegion.isEmpty()) {
            return safeCity + ", " + safeRegion;
        }
        if (!safeCity.isEmpty()) return safeCity;
        if (!safeRegion.isEmpty()) return safeRegion;
        return "Not set";
    }
%>
<%
    String storageIdParam = request.getParameter("storageID");
    String trimmed = (storageIdParam != null) ? storageIdParam.trim() : "";
    Integer storageId = null;
    String message = null;
    boolean hasRecord = false;

    String company = null;
    String contactPerson = null;
    String contactNumber = null;
    String email = null;
    String address = null;
    String location = null;
    String statusLabel = "Inactive";

    if (!trimmed.isEmpty()) {
        try {
            storageId = Integer.parseInt(trimmed);
        } catch (NumberFormatException ex) {
            message = "Storage ID must be numeric.";
        }
    }

    if (message == null && storageId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT s.storageID, s.companyName, s.contactPerson, s.contactNumber, s.email, s.address, "
                       + "s.status, ci.cityName, r.regionName "
                       + "FROM storage s "
                       + "INNER JOIN City ci ON s.cityID = ci.cityID "
                       + "LEFT JOIN Region r ON ci.regionID = r.regionID "
                       + "WHERE s.storageID = ?";

            try (Connection conn = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                        "root",
                        "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, storageId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        hasRecord = true;
                        company = rs.getString("companyName");
                        contactPerson = rs.getString("contactPerson");
                        contactNumber = rs.getString("contactNumber");
                        email = rs.getString("email");
                        address = rs.getString("address");
                        location = formatLocation(rs.getString("cityName"), rs.getString("regionName"));
                        statusLabel = rs.getInt("status") == 1 ? "Active" : "Inactive";
                    } else {
                        message = "Storage not found.";
                    }
                }
            }
        } catch (Exception ex) {
            message = "Error loading storage: " + esc(ex.getMessage());
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Storage View</title>
</head>
<body>
    <h1>Storage View</h1>

    <form method="get" action="storageView.jsp">
        <label for="storageID">Storage ID:</label><br>
        <input type="number" id="storageID" name="storageID" value="<%= esc(trimmed) %>" required>
        <button type="submit">Load</button>
        <a href="storageLogin.html">Back</a>
    </form>

    <% if (message != null) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <% if (hasRecord) { %>
        <h2>Storage #<%= storageId %></h2>
        <p><strong>Company:</strong> <%= esc(company) %></p>
        <p><strong>Location:</strong> <%= esc(location) %></p>
        <p><strong>Contact Person:</strong> <%= esc(contactPerson) %></p>
        <p><strong>Contact Number:</strong> <%= esc(contactNumber) %></p>
        <p><strong>Email:</strong> <%= esc(email) %></p>
        <p><strong>Address:</strong> <%= esc(address) %></p>
        <p><strong>Status:</strong> <%= esc(statusLabel) %></p>
        <p><a href="updateStorage.jsp?storageID=<%= storageId %>">Edit this storage</a></p>
    <% } %>
</body>
</html>
