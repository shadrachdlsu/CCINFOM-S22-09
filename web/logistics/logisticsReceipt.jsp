<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }

    private static class LineItem {
        String cropName;
        int qty;
        int price;
        BigDecimal lineTotal;
    }
%>
<%
    String orderIdParam = request.getParameter("orderID");
    String logisticIdParam = request.getParameter("logisticID");
    Long orderId = null;
    Integer logisticId = null;
    String error = null;

    try { orderId = Long.parseLong(orderIdParam != null ? orderIdParam.trim() : ""); }
    catch (Exception ex) { error = "Order ID is required."; }

    if (error == null && logisticIdParam != null && !logisticIdParam.trim().isEmpty()) {
        try { logisticId = Integer.parseInt(logisticIdParam.trim()); } catch (Exception ignore) {}
    }

    String clientName = null;
    String deliveryCity = null;
    String deliveryAddress = null;
    java.sql.Date orderDate = null;
    String paymentMethod = null;
    String paymentStatus = null;
    java.sql.Timestamp paymentDate = null;
    BigDecimal paymentAmount = BigDecimal.ZERO;
    List<LineItem> items = new ArrayList<>();

    if (error == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword")) {

                Integer orderLogistic = null;
                String orderSql = "SELECT o.orderID, o.orderDate, o.deliveryAddress, c.name AS clientName, ci.cityName AS deliveryCity, o.logisticID, "
                                + "(SELECT paymentMethod FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentMethod, "
                                + "(SELECT paymentStatus FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentStatus, "
                                + "(SELECT paymentDate FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentDate, "
                                + "(SELECT paymentAmount FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentAmount "
                                + "FROM orders o "
                                + "LEFT JOIN clients c ON o.clientID = c.clientID "
                                + "LEFT JOIN city ci ON o.deliveryCityID = ci.cityID "
                                + "WHERE o.orderID = ?";
                try (PreparedStatement ps = conn.prepareStatement(orderSql)) {
                    ps.setLong(1, orderId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            orderDate = rs.getDate("orderDate");
                            deliveryAddress = rs.getString("deliveryAddress");
                            clientName = rs.getString("clientName");
                            deliveryCity = rs.getString("deliveryCity");
                            orderLogistic = (Integer) rs.getObject("logisticID");
                            paymentMethod = rs.getString("paymentMethod");
                            paymentStatus = rs.getString("paymentStatus");
                            paymentDate = rs.getTimestamp("paymentDate");
                            paymentAmount = rs.getBigDecimal("paymentAmount");
                        } else {
                            error = "Order not found.";
                        }
                    }
                }

                if (error == null && logisticId != null && orderLogistic != null && !orderLogistic.equals(logisticId)) {
                    error = "This order is not assigned to you.";
                }

                if (error == null) {
                    String itemSql = "SELECT od.orderQuantity, od.orderPrice, cr.cropName "
                                   + "FROM orderdetails od "
                                   + "LEFT JOIN crops cr ON cr.cropID = od.cropID "
                                   + "WHERE od.orderID = ?";
                    try (PreparedStatement ps = conn.prepareStatement(itemSql)) {
                        ps.setLong(1, orderId);
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                LineItem li = new LineItem();
                                li.qty = rs.getInt("orderQuantity");
                                li.price = rs.getInt("orderPrice");
                                li.cropName = rs.getString("cropName");
                                li.lineTotal = BigDecimal.valueOf((long) li.qty * li.price);
                                items.add(li);
                            }
                        }
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    BigDecimal computedTotal = BigDecimal.ZERO;
    for (LineItem li : items) {
        computedTotal = computedTotal.add(li.lineTotal);
    }
    if (paymentAmount == null || paymentAmount.compareTo(BigDecimal.ZERO) == 0) {
        paymentAmount = computedTotal;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>COD Receipt</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 720px; margin: 24px auto; }
        .card { border: 1px solid #e5e7eb; border-radius: 12px; padding: 16px; margin-bottom: 16px; }
        .muted { color: #6b7280; }
        table { width: 100%; border-collapse: collapse; margin-top: 8px; }
        th, td { padding: 8px; border-bottom: 1px solid #e5e7eb; text-align: left; }
        th { background: #f6f7fb; }
        .actions { margin-top: 12px; }
        button { padding: 8px 12px; border: 1px solid #111; border-radius: 8px; background: #2563eb; color:#fff; cursor:pointer; }
    </style>
</head>
<body>
    <h1>COD Receipt</h1>
    <% if (error != null) { %>
        <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
    <% } else { %>
        <div class="card">
            <h2>Order #<%= orderId %></h2>
            <p class="muted">Date: <%= orderDate != null ? orderDate.toString() : "N/A" %></p>
            <p><strong>Client:</strong> <%= esc(clientName != null ? clientName : "N/A") %></p>
            <p><strong>Delivery:</strong> <%= esc(deliveryCity != null ? deliveryCity : "N/A") %> <% if (deliveryAddress != null) { %><br><span class="muted"><%= esc(deliveryAddress) %></span><% } %></p>
            <p><strong>Payment:</strong> <%= esc(paymentMethod != null ? paymentMethod : "COD") %> | <%= esc(paymentStatus != null ? paymentStatus : "unpaid") %></p>
            <p><strong>Amount:</strong> <%= paymentAmount != null ? paymentAmount : computedTotal %></p>
            <p class="muted">Updated: <%= paymentDate != null ? paymentDate.toString() : "N/A" %></p>
        </div>

        <div class="card">
            <h3>Items</h3>
            <table>
                <thead>
                    <tr>
                        <th>Crop</th>
                        <th>Qty</th>
                        <th>Price</th>
                        <th>Line total</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (LineItem li : items) { %>
                        <tr>
                            <td><%= esc(li.cropName != null ? li.cropName : "Crop") %></td>
                            <td><%= li.qty %></td>
                            <td><%= li.price %></td>
                            <td><%= li.lineTotal %></td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
            <p><strong>Total:</strong> <%= computedTotal %></p>
        </div>

        <div class="actions">
            <button onclick="window.print()">Print</button>
            <a href="logisticsOrderView.jsp?logisticID=<%= logisticId != null ? logisticId : "" %>">Back</a>
        </div>
    <% } %>
</body>
</html>
