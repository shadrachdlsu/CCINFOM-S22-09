<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;");
    }

    private static class OrderRow {
        long orderId;
        java.sql.Date orderDate;
        int statusId;
        String remarks;
        String deliveryAddress;
        Integer deliveryCityId;
        String cropName;
        int quantity;
        int price;
        String gradeName;
        String farmerName;
        BigDecimal lineTotal;
    }
%>
<%
    String farmerIdParam = request.getParameter("farmerID");
    Integer farmerId = null;
    String error = null;
    List<OrderRow> rows = new ArrayList<>();
    Map<Long, BigDecimal> orderTotals = new LinkedHashMap<>();
    BigDecimal grandTotal = BigDecimal.ZERO;

    try {
        farmerId = Integer.parseInt(farmerIdParam != null ? farmerIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Farmer ID is missing or invalid.";
    }

    if (error == null && farmerId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT o.orderID, o.orderDate, o.statusID, o.remarks, o.deliveryAddress, o.deliveryCityID, "
                       + "od.orderQuantity, od.orderPrice, cr.cropName, f.name AS farmerName "
                       + "FROM orders o "
                       + "JOIN orderdetails od ON od.orderID = o.orderID "
                       + "LEFT JOIN crops cr ON od.cropID = cr.cropID "
                       + "LEFT JOIN farmers f ON od.farmerID = f.farmerID "
                       + "WHERE o.farmerID = ? "
                       + "ORDER BY o.orderDate DESC, o.orderID DESC";

            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, farmerId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderRow r = new OrderRow();
                        r.orderId = rs.getLong("orderID");
                        r.orderDate = rs.getDate("orderDate");
                        r.statusId = rs.getInt("statusID");
                        r.remarks = rs.getString("remarks");
                        r.deliveryAddress = rs.getString("deliveryAddress");
                        r.deliveryCityId = (Integer) rs.getObject("deliveryCityID");
                        r.quantity = rs.getInt("orderQuantity");
                        r.price = rs.getInt("orderPrice");
                        r.cropName = rs.getString("cropName");
                        r.gradeName = null;
                        r.farmerName = rs.getString("farmerName");
                        r.lineTotal = BigDecimal.valueOf((long) r.price * r.quantity);
                        rows.add(r);

                        orderTotals.putIfAbsent(r.orderId, BigDecimal.ZERO);
                        orderTotals.put(r.orderId, orderTotals.get(r.orderId).add(r.lineTotal));
                        grandTotal = grandTotal.add(r.lineTotal);
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Order history</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            :root {
                font-family: "Segoe UI", system-ui, -apple-system, BlinkMacSystemFont, sans-serif;
                color-scheme: light dark;
                --surface: rgba(255, 255, 255, 0.95);
                --text: #0b1324;
                --muted: #6b7280;
                --accent: #2563eb;
                --border: rgba(15, 23, 42, 0.1);
            }

            @media (prefers-color-scheme: dark) {
                :root {
                    --surface: rgba(17, 24, 39, 0.9);
                    --text: #e5e7eb;
                    --muted: #9ca3af;
                    --border: rgba(255, 255, 255, 0.12);
                }
            }

            * { box-sizing: border-box; }
            body {
                margin: 0;
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 2rem;
                background: radial-gradient(circle at top, #eef2ff, #f8fafc);
                color: var(--text);
            }

            main {
                width: min(900px, 100%);
                background: var(--surface);
                border-radius: 20px;
                padding: 2rem;
                box-shadow: 0 25px 60px rgba(15, 23, 42, 0.15);
                border: 1px solid var(--border);
            }

            h1 { margin: 0; font-size: 1.7rem; letter-spacing: -0.02em; }
            .muted { color: var(--muted); margin: 0.35rem 0 1rem; }
            .table {
                width: 100%;
                border-collapse: collapse;
                border-spacing: 0;
                background: var(--surface);
                border-radius: 12px;
                overflow: hidden;
                border: 1px solid var(--border);
                margin-top: 1rem;
            }
            .table th, .table td {
                padding: 0.7rem 0.85rem;
                text-align: left;
                font-size: 0.95rem;
            }
            .table th {
                background: rgba(0, 0, 0, 0.03);
                font-weight: 700;
            }
            .table tbody tr:nth-child(odd) td {
                background: rgba(0, 0, 0, 0.02);
            }
            .total {
                margin-top: 1rem;
                font-weight: 700;
            }
            .back {
                display: inline-flex;
                margin-top: 1.2rem;
                text-decoration: none;
                font-weight: 600;
                color: var(--accent);
            }
        </style>
    </head>
    <body>
        <main>
            <h1>Your Orders</h1>
            <p class="muted">Farmer ID: <%= farmerId != null ? farmerId : "N/A" %></p>

            <% if (error != null) { %>
                <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
            <% } else if (rows.isEmpty()) { %>
                <p class="muted">No orders found.</p>
            <% } else { %>
                <table class="table">
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Item</th>
                            <th>Qty</th>
                            <th>Price</th>
                            <th>Line total</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : rows) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td>
                                    <%= esc(r.cropName != null ? r.cropName : "Crop") %>
                                    <% if (r.gradeName != null) { %>
                                        (<%= esc(r.gradeName) %>)
                                    <% } %>
                                </td>
                                <td><%= r.quantity %></td>
                                <td>PHP <%= r.price %></td>
                                <td>PHP <%= r.lineTotal %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
                <p class="total">Total paid: PHP <%= grandTotal %></p>
            <% } %>

            <a class="back" href="farmerViewSelf.jsp?<%= farmerId != null ? "farmerID=" + farmerId : "" %>">Back to profile</a>
        </main>
    </body>
</html>
