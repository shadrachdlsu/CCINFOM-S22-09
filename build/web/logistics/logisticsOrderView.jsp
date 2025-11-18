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

    private static class OrderRow {
        long orderId;
        java.sql.Date orderDate;
        String clientName;
        String deliveryCity;
        String address;
        String statusName;
        int statusId;
        int totalQty;
        int totalPrice;
    }
%>
<%
    String logisticIdParam = request.getParameter("logisticID");
    Integer logisticId = null;
    String error = null;

    try {
        logisticId = Integer.parseInt(logisticIdParam != null ? logisticIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Logistics ID is required.";
    }

    List<OrderRow> unclaimed = new ArrayList<>();
    List<OrderRow> myOrders = new ArrayList<>();
    Map<Integer, String> statusMap = new LinkedHashMap<>();

    if (error == null && "POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String orderIdParam = request.getParameter("orderID");
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword")) {
                if ("claim".equals(action)) {
                    long oid = Long.parseLong(orderIdParam);
                    String claimSql = "UPDATE orders SET logisticID = ? WHERE orderID = ? AND logisticID IS NULL";
                    try (PreparedStatement ps = conn.prepareStatement(claimSql)) {
                        ps.setInt(1, logisticId);
                        ps.setLong(2, oid);
                        int updated = ps.executeUpdate();
                        if (updated == 0) {
                            error = "Order already claimed or not found.";
                        }
                    }
                } else if ("status".equals(action)) {
                    long oid = Long.parseLong(orderIdParam);
                    int statusId = Integer.parseInt(request.getParameter("statusID"));
                    String statusSql = "UPDATE orders SET statusID = ? WHERE orderID = ? AND logisticID = ?";
                    try (PreparedStatement ps = conn.prepareStatement(statusSql)) {
                        ps.setInt(1, statusId);
                        ps.setLong(2, oid);
                        ps.setInt(3, logisticId);
                        int updated = ps.executeUpdate();
                        if (updated == 0) {
                            error = "Unable to update status for this order.";
                        }
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    if (error == null && logisticId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword")) {

                // status list
                try (PreparedStatement ps = conn.prepareStatement("SELECT orderStatusID, orderStatusName FROM orderstatus");
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        statusMap.put(rs.getInt("orderStatusID"), rs.getString("orderStatusName"));
                    }
                }

                String baseSelect = "SELECT o.orderID, o.orderDate, o.statusID, o.deliveryAddress, ci.cityName AS deliveryCity, "
                                  + "c.name AS clientName, "
                                  + "(SELECT SUM(od.orderQuantity) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalQty, "
                                  + "(SELECT SUM(od.orderQuantity * od.orderPrice) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalPrice "
                                  + "FROM orders o "
                                  + "LEFT JOIN clients c ON o.clientID = c.clientID "
                                  + "LEFT JOIN city ci ON o.deliveryCityID = ci.cityID ";

                // unclaimed
                String unclaimedSql = baseSelect + "WHERE o.logisticID IS NULL ORDER BY o.orderDate DESC, o.orderID DESC";
                try (PreparedStatement ps = conn.prepareStatement(unclaimedSql);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderRow r = new OrderRow();
                        r.orderId = rs.getLong("orderID");
                        r.orderDate = rs.getDate("orderDate");
                        r.statusId = rs.getInt("statusID");
                        r.statusName = statusMap.getOrDefault(r.statusId, "Unknown");
                        r.deliveryCity = rs.getString("deliveryCity");
                        r.address = rs.getString("deliveryAddress");
                        r.clientName = rs.getString("clientName");
                        r.totalQty = rs.getObject("totalQty") != null ? rs.getInt("totalQty") : 0;
                        r.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                        unclaimed.add(r);
                    }
                }

                // my orders
                String mySql = baseSelect + "WHERE o.logisticID = ? ORDER BY o.orderDate DESC, o.orderID DESC";
                try (PreparedStatement ps = conn.prepareStatement(mySql)) {
                    ps.setInt(1, logisticId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            OrderRow r = new OrderRow();
                            r.orderId = rs.getLong("orderID");
                            r.orderDate = rs.getDate("orderDate");
                            r.statusId = rs.getInt("statusID");
                            r.statusName = statusMap.getOrDefault(r.statusId, "Unknown");
                            r.deliveryCity = rs.getString("deliveryCity");
                            r.address = rs.getString("deliveryAddress");
                            r.clientName = rs.getString("clientName");
                            r.totalQty = rs.getObject("totalQty") != null ? rs.getInt("totalQty") : 0;
                            r.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                            // hide completed/closed orders from current list
                            boolean isDone = "completed".equalsIgnoreCase(r.statusName) || r.statusId == 4;
                            if (!isDone) {
                                myOrders.add(r);
                            }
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
        <title>Logistics Orders</title>
        <style>
            body { font-family: Arial, sans-serif; max-width: 1000px; margin: 32px auto; }
            h2 { margin-top: 24px; }
            table { width: 100%; border-collapse: collapse; margin-top: 8px; }
            th, td { padding: 8px; border-bottom: 1px solid #e5e7eb; text-align: left; }
            th { background: #f6f7fb; }
            .muted { color: #6b7280; }
            .actions form { display: inline; }
            .btn { padding: 6px 10px; border-radius: 6px; border: 1px solid #222; background: #2563eb; color:#fff; cursor:pointer; }
            .btn.secondary { background:#f3f4f6; color:#111; }
        </style>
    </head>
    <body>
        <h1>Logistics Orders</h1>
        <p class="muted">Logistics ID: <%= logisticId != null ? logisticId : "N/A" %></p>
        <p><a href="logisticsView.jsp?<%= logisticId != null ? "logisticID=" + logisticId : "" %>">My logistics profile</a></p>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } else { %>
            <h2>Unclaimed orders</h2>
            <% if (unclaimed.isEmpty()) { %>
                <p class="muted">No unassigned orders.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Client</th>
                            <th>City</th>
                            <th>Qty</th>
                            <th>Total</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : unclaimed) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td><%= esc(r.clientName) %></td>
                                <td><%= esc(r.deliveryCity) %></td>
                                <td><%= r.totalQty %></td>
                                <td>PHP <%= r.totalPrice %></td>
                                <td class="actions">
                                    <form method="post" action="logisticsOrderView.jsp?logisticID=<%= logisticId %>">
                                        <input type="hidden" name="orderID" value="<%= r.orderId %>">
                                        <input type="hidden" name="action" value="claim">
                                        <button type="submit" class="btn">Claim</button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>

            <h2>My orders</h2>
            <% if (myOrders.isEmpty()) { %>
                <p class="muted">No orders assigned to you.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Client</th>
                            <th>City</th>
                            <th>Qty</th>
                            <th>Total</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : myOrders) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td><%= esc(r.clientName) %></td>
                                <td><%= esc(r.deliveryCity) %></td>
                                <td><%= r.totalQty %></td>
                                <td>PHP <%= r.totalPrice %></td>
                                <td>
                                    <form method="post" action="logisticsOrderView.jsp?logisticID=<%= logisticId %>" style="display:flex; gap:6px; align-items:center;">
                                        <input type="hidden" name="orderID" value="<%= r.orderId %>">
                                        <input type="hidden" name="action" value="status">
                                        <select name="statusID">
                                            <% for (Map.Entry<Integer,String> e : statusMap.entrySet()) { %>
                                                <option value="<%= e.getKey() %>" <%= e.getKey() == r.statusId ? "selected" : "" %>><%= esc(e.getValue()) %></option>
                                            <% } %>
                                        </select>
                                        <button type="submit" class="btn secondary">Update</button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        <% } %>
    </body>
</html>
