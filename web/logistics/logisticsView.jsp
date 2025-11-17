<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }

    private String formatLocation(String city, String region) {
        String safeCity = (city == null) ? "" : city.trim();
        String safeRegion = (region == null) ? "" : region.trim();
        if (!safeCity.isEmpty() && !safeRegion.isEmpty()) return safeCity + ", " + safeRegion;
        if (!safeCity.isEmpty()) return safeCity;
        if (!safeRegion.isEmpty()) return safeRegion;
        return "Not set";
    }
%>
<%
    String logisticIdParam = request.getParameter("logisticID");
    String trimmed = (logisticIdParam != null) ? logisticIdParam.trim() : "";
    Integer logisticId = null;
    String message = null;
    boolean hasRecord = false;

    String plate = null;
    String city = null;
    String region = null;
    String vehicleType = null;
    String contactPerson = null;
    String contactNumber = null;
    String email = null;
    String address = null;
    String statusLabel = "Inactive";

    if (!trimmed.isEmpty()) {
        try {
            logisticId = Integer.parseInt(trimmed);
        } catch (NumberFormatException ex) {
            message = "Logistics ID must be numeric.";
        }
    }

    if (message == null && logisticId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT l.logisticID, l.licenseplate, l.contactPerson, l.contactNumber, l.email, l.address, l.status, "
                       + "ci.cityName, r.regionName, vt.vehicleTypeName "
                       + "FROM Logistics l "
                       + "INNER JOIN City ci ON l.cityID = ci.cityID "
                       + "LEFT JOIN Region r ON ci.regionID = r.regionID "
                       + "INNER JOIN VehicleTypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                       + "WHERE l.logisticID = ?";

            try (Connection conn = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                        "root",
                        "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        hasRecord = true;
                        plate = rs.getString("licenseplate");
                        city = rs.getString("cityName");
                        region = rs.getString("regionName");
                        vehicleType = rs.getString("vehicleTypeName");
                        contactPerson = rs.getString("contactPerson");
                        contactNumber = rs.getString("contactNumber");
                        email = rs.getString("email");
                        address = rs.getString("address");
                        statusLabel = rs.getInt("status") == 1 ? "Active" : "Inactive";
                    } else {
                        message = "Logistics record not found.";
                    }
                }
            }
        } catch (Exception ex) {
            message = "Error loading logistics: " + esc(ex.getMessage());
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Logistics View</title>
</head>
<body>
    <h1>Logistics View</h1>

    <form method="get" action="logisticsView.jsp">
        <label for="logisticID">Logistics ID:</label><br>
        <input type="number" id="logisticID" name="logisticID" value="<%= esc(trimmed) %>" required>
        <button type="submit">Load</button>
        <a href="logisticsLogin.html">Back</a>
    </form>

    <% if (message != null) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <% if (hasRecord) { %>
        <h2>Logistics #<%= logisticId %></h2>
        <p><strong>License Plate:</strong> <%= esc(plate) %></p>
        <p><strong>Location:</strong> <%= esc(formatLocation(city, region)) %></p>
        <p><strong>Vehicle Type:</strong> <%= esc(vehicleType) %></p>
        <p><strong>Contact Person:</strong> <%= esc(contactPerson) %></p>
        <p><strong>Contact Number:</strong> <%= esc(contactNumber) %></p>
        <p><strong>Email:</strong> <%= esc(email) %></p>
        <p><strong>Address:</strong> <%= esc(address) %></p>
        <p><strong>Status:</strong> <%= esc(statusLabel) %></p>
        <p><a href="updateLogistics.jsp?logisticID=<%= logisticId %>">Edit this logistics record</a></p>
    <% } %>
</body>
</html>
