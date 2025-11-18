<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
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

    private static class OrderSummary {
        long orderId;
        java.sql.Date orderDate;
        String clientName;
        String deliveryCity;
        String statusName;
        int totalQty;
        int totalPrice;
    }
%>
<%
    String logisticIdParam = request.getParameter("logisticID");
    Integer logisticId = null;
    String error = null;
    String license = null;
    String contactPerson = null;
    String contactNumber = null;
    String email = null;
    String address = null;
    String location = null;
    String vehicleType = null;
    String statusLabel = null;
    List<OrderSummary> myOrders = new ArrayList<>();
    List<String> statuses = new ArrayList<>();
    Map<Integer, String> statusMap = new HashMap<>();

    try {
        logisticId = Integer.parseInt(logisticIdParam != null ? logisticIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Logistics ID is required.";
    }

    if (error == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword")) {

                // logistics info
                String infoSql = "SELECT l.licenseplate, l.contactPerson, l.contactNumber, l.email, l.address, l.status, "
                               + "ci.cityName, r.regionName, vt.vehicleTypeName "
                               + "FROM Logistics l "
                               + "INNER JOIN City ci ON l.cityID = ci.cityID "
                               + "LEFT JOIN Region r ON ci.regionID = r.regionID "
                               + "INNER JOIN VehicleTypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                               + "WHERE l.logisticID = ?";
                try (PreparedStatement ps = conn.prepareStatement(infoSql)) {
                    ps.setInt(1, logisticId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            license = rs.getString("licenseplate");
                            contactPerson = rs.getString("contactPerson");
                            contactNumber = rs.getString("contactNumber");
                            email = rs.getString("email");
                            address = rs.getString("address");
                            location = formatLocation(rs.getString("cityName"), rs.getString("regionName"));
                            vehicleType = rs.getString("vehicleTypeName");
                            statusLabel = rs.getInt("status") == 1 ? "Active" : "Inactive";
                        } else {
                            error = "Logistics record not found.";
                        }
                    }
                }

                // status options
                String statusSql = "SELECT orderStatusID, orderStatusName FROM orderstatus";
                try (PreparedStatement ps = conn.prepareStatement(statusSql);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        statusMap.put(rs.getInt("orderStatusID"), rs.getString("orderStatusName"));
                    }
                }

                // my orders summary
                String orderSql = "SELECT o.orderID, o.orderDate, c.name AS clientName, ci.cityName AS deliveryCity, "
                                + "o.statusID, "
                                + "(SELECT SUM(od.orderQuantity) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalQty, "
                                + "(SELECT SUM(od.orderQuantity * od.orderPrice) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalPrice "
                                + "FROM orders o "
                                + "LEFT JOIN clients c ON o.clientID = c.clientID "
                                + "LEFT JOIN city ci ON o.deliveryCityID = ci.cityID "
                                + "WHERE o.logisticID = ? "
                                + "ORDER BY o.orderDate DESC, o.orderID DESC";
                try (PreparedStatement ps = conn.prepareStatement(orderSql)) {
                    ps.setInt(1, logisticId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            OrderSummary os = new OrderSummary();
                            os.orderId = rs.getLong("orderID");
                            os.orderDate = rs.getDate("orderDate");
                            os.clientName = rs.getString("clientName");
                            os.deliveryCity = rs.getString("deliveryCity");
                            int statusId = rs.getInt("statusID");
                            os.statusName = statusMap.getOrDefault(statusId, "Unknown");
                            os.totalQty = rs.getObject("totalQty") != null ? rs.getInt("totalQty") : 0;
                            os.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                            myOrders.add(os);
                        }
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>My Logistics View</title>
        <style>
            body { font-family: Arial, sans-serif; max-width: 900px; margin: 32px auto; }
            .card { border: 1px solid #ccc; border-radius: 12px; padding: 16px; margin-bottom: 16px; }
            .orders table { width: 100%; border-collapse: collapse; }
            .orders th, .orders td { padding: 8px; border-bottom: 1px solid #e5e7eb; text-align: left; }
            .orders th { background: #f6f7fb; }
            .muted { color: #6b7280; }
        </style>
    </head>
    <body>
        <h1>My Logistics Profile</h1>
        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } else { %>
            <div class="card">
                <h2>Logistics #<%= logisticId %></h2>
                <p><strong>License Plate:</strong> <%= esc(license) %></p>
                <p><strong>Vehicle Type:</strong> <%= esc(vehicleType) %></p>
                <p><strong>Contact Person:</strong> <%= esc(contactPerson) %></p>
                <p><strong>Contact Number:</strong> <%= esc(contactNumber) %></p>
                <p><strong>Email:</strong> <%= esc(email) %></p>
                <p><strong>Address:</strong> <%= esc(address) %></p>
                <p><strong>Location:</strong> <%= esc(location) %></p>
                <p><strong>Status:</strong> <%= esc(statusLabel) %></p>
                <p><a href="logisticsOrderView.jsp?logisticID=<%= logisticId %>">View available orders</a></p>
            </div>

            <div class="card orders">
                <h3>My Orders</h3>
                <% if (myOrders.isEmpty()) { %>
                    <p class="muted">No orders claimed yet.</p>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>Order</th>
                                <th>Date</th>
                                <th>Client</th>
                                <th>City</th>
                                <th>Status</th>
                                <th>Qty</th>
                                <th>Total</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (OrderSummary os : myOrders) { %>
                                <tr>
                                    <td>#<%= os.orderId %></td>
                                    <td><%= os.orderDate != null ? os.orderDate.toString() : "N/A" %></td>
                                    <td><%= esc(os.clientName) %></td>
                                    <td><%= esc(os.deliveryCity) %></td>
                                    <td><%= esc(os.statusName) %></td>
                                    <td><%= os.totalQty %></td>
                                    <td>PHP <%= os.totalPrice %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        <% } %>
    </body>
</html>
