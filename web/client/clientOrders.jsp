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
        String paymentMethod;
        String paymentStatus;
    }

    private static class ProductSummary {
        String cropName;
        long orderLines;
        long totalQuantity;
        BigDecimal totalAmount;
    }
%>
<%
    String clientIdParam = request.getParameter("clientID");
    Integer clientId = null;
    String error = null;
    String startDateParam = request.getParameter("startDate");
    String endDateParam = request.getParameter("endDate");
    java.sql.Date startDate = null;
    java.sql.Date endDate = null;
    List<OrderRow> rows = new ArrayList<>();
    Map<Long, BigDecimal> orderTotals = new LinkedHashMap<>();
    BigDecimal grandTotal = BigDecimal.ZERO;
    List<ProductSummary> summaries = new ArrayList<>();

    try {
        clientId = Integer.parseInt(clientIdParam != null ? clientIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Client ID is missing or invalid.";
    }

    if (error == null && clientId != null) {
        try {
            if (startDateParam != null && !startDateParam.trim().isEmpty()) {
                startDate = java.sql.Date.valueOf(startDateParam.trim());
            }
            if (endDateParam != null && !endDateParam.trim().isEmpty()) {
                endDate = java.sql.Date.valueOf(endDateParam.trim());
            }
        } catch (IllegalArgumentException ex) {
            error = "Invalid date range.";
        }
    }

    if (error == null && clientId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            StringBuilder sql = new StringBuilder();
            sql.append("SELECT o.orderID, o.orderDate, o.statusID, o.remarks, o.deliveryAddress, o.deliveryCityID, ")
               .append("od.orderQuantity, od.orderPrice, cr.cropName, f.name AS farmerName, cg.gradeName, ")
               .append("(SELECT paymentMethod FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentMethod, ")
               .append("(SELECT paymentStatus FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentStatus ")
               .append("FROM orders o ")
               .append("JOIN orderdetails od ON od.orderID = o.orderID ")
               .append("LEFT JOIN crops cr ON od.cropID = cr.cropID ")
               .append("LEFT JOIN farmers f ON od.farmerID = f.farmerID ")
               .append("LEFT JOIN (")
               .append("    SELECT ci.cropID, ci.farmerID, ci.price, MAX(ci.cropGrade) AS cropGrade ")
               .append("    FROM cropinventory ci ")
               .append("    GROUP BY ci.cropID, ci.farmerID, ci.price")
               .append(") inv ON inv.cropID = od.cropID AND inv.farmerID = od.farmerID AND inv.price = od.orderPrice ")
               .append("LEFT JOIN cropgrades cg ON inv.cropGrade = cg.gradeID ")
               .append("WHERE o.clientID = ? ");
            List<Object> params = new ArrayList<>();
            params.add(clientId);
            if (startDate != null) {
                sql.append("AND o.orderDate >= ? ");
                params.add(startDate);
            }
            if (endDate != null) {
                sql.append("AND o.orderDate <= ? ");
                params.add(endDate);
            }
            sql.append("ORDER BY o.orderDate DESC, o.orderID DESC");

            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                int idx = 1;
                for (Object p : params) {
                    if (p instanceof Integer) ps.setInt(idx++, (Integer) p);
                    else if (p instanceof java.sql.Date) ps.setDate(idx++, (java.sql.Date) p);
                }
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
                        r.gradeName = rs.getString("gradeName");
                        r.farmerName = rs.getString("farmerName");
                        r.paymentMethod = rs.getString("paymentMethod");
                        r.paymentStatus = rs.getString("paymentStatus");
                        r.lineTotal = BigDecimal.valueOf((long) r.price * r.quantity);
                        rows.add(r);

                        orderTotals.putIfAbsent(r.orderId, BigDecimal.ZERO);
                        orderTotals.put(r.orderId, orderTotals.get(r.orderId).add(r.lineTotal));
                        grandTotal = grandTotal.add(r.lineTotal);
                    }
                }

                StringBuilder summarySql = new StringBuilder();
                summarySql.append("SELECT cr.cropName AS cropName, ")
                          .append("SUM(od.orderQuantity) AS totalQuantity, ")
                          .append("SUM(od.orderQuantity * od.orderPrice) AS totalAmount, ")
                          .append("COUNT(*) AS orderLines ")
                          .append("FROM orders o ")
                          .append("JOIN orderdetails od ON od.orderID = o.orderID ")
                          .append("LEFT JOIN crops cr ON od.cropID = cr.cropID ")
                          .append("WHERE o.clientID = ? ");
                List<Object> summaryParams = new ArrayList<>();
                summaryParams.add(clientId);
                if (startDate != null) {
                    summarySql.append("AND o.orderDate >= ? ");
                    summaryParams.add(startDate);
                }
                if (endDate != null) {
                    summarySql.append("AND o.orderDate <= ? ");
                    summaryParams.add(endDate);
                }
                summarySql.append("GROUP BY cr.cropName ORDER BY totalAmount DESC");

                try (PreparedStatement ps2 = conn.prepareStatement(summarySql.toString())) {
                    int idx2 = 1;
                    for (Object p : summaryParams) {
                        if (p instanceof Integer) ps2.setInt(idx2++, (Integer) p);
                        else if (p instanceof java.sql.Date) ps2.setDate(idx2++, (java.sql.Date) p);
                    }
                    try (ResultSet rs2 = ps2.executeQuery()) {
                        while (rs2.next()) {
                            ProductSummary s = new ProductSummary();
                            s.cropName = rs2.getString("cropName");
                            s.orderLines = rs2.getLong("orderLines");
                            s.totalQuantity = rs2.getLong("totalQuantity");
                            s.totalAmount = rs2.getBigDecimal("totalAmount");
                            summaries.add(s);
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
            .item-title {
                font-weight: 600;
                letter-spacing: -0.01em;
            }
            .item-meta {
                margin-top: 0.35rem;
                display: flex;
                flex-direction: column;
                gap: 0.2rem;
            }
            .item-meta .muted {
                margin: 0;
                font-size: 0.85rem;
            }
            .pill {
                display: inline-flex;
                align-items: center;
                padding: 0.15rem 0.6rem;
                border-radius: 999px;
                font-size: 0.8rem;
                font-weight: 600;
                background: rgba(37, 99, 235, 0.12);
                color: #1d4ed8;
                width: fit-content;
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
            <div class="actions" style="display:flex; align-items:center; gap:1rem; margin-bottom:1rem;">
                    <a class="back" href="clientViewSelf.jsp?<%= clientId != null ? "clientID=" + clientId : "" %>"style="
                        display:inline-block;
                        padding:0.6rem 1rem;
                        border:none;
                        border-radius:8px;
                        background:var(--accent);
                        color:#fff;
                        font-weight:700;
                        font-size:1.4rem;
                        cursor:pointer;
                        text-decoration:none;
                    ">&lt;</a>

                <h1 style="margin:0;">Your Orders</h1>
            </div>
            
            <p class="muted">Client ID: <%= clientId != null ? clientId : "N/A" %></p>

            <% if (error != null) { %>
                <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
            <% } else if (rows.isEmpty()) { %>
                <p class="muted">No orders found.</p>
            <% } else { %>
                <form method="get" action="clientOrders.jsp" style="display:flex; gap:8px; flex-wrap:wrap; align-items:flex-end;">
                    <input type="hidden" name="clientID" value="<%= clientId %>">
                    <label>Start date<br><input type="date" name="startDate" value="<%= esc(startDateParam != null ? startDateParam : "") %>"></label>
                    <label>End date<br><input type="date" name="endDate" value="<%= esc(endDateParam != null ? endDateParam : "") %>"></label>
                    <button type="submit" class="back">Filter</button>
                </form>
                <table class="table">
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Item</th>
                            <th>Qty</th>
                            <th>Price</th>
                            <th>Line total</th>
                            <th>Payment</th>
                            <th>Receipt</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : rows) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td>
                                    <div class="item-title"><%= esc(r.cropName != null ? r.cropName : "Crop") %></div>
                                    <div class="item-meta">
                                        <span class="pill">Grade: <%= esc(r.gradeName != null ? r.gradeName : "Not tagged") %></span>
                                        <span class="muted">Farmer: <%= esc(r.farmerName != null ? r.farmerName : "Unknown") %></span>
                                    </div>
                                </td>
                                <td><%= r.quantity %></td>
                                <td>PHP <%= r.price %></td>
                                <td>PHP <%= r.lineTotal %></td>
                                <td>
                                    <strong><%= esc(r.paymentMethod != null ? r.paymentMethod : "N/A") %></strong><br>
                                    <span class="muted"><%= esc(r.paymentStatus != null ? r.paymentStatus : "unknown") %></span>
                                </td>
                                <td>
                                    <a href="clientReceipt.jsp?orderID=<%= r.orderId %>&clientID=<%= clientId %>">Receipt</a>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
                <p class="total">Total paid: PHP <%= grandTotal %></p>
                <h2 style="margin-top:1.5rem;">Totals by product</h2>
                <table class="table">
                    <thead>
                        <tr>
                            <th>Product</th>
                            <th>Times ordered</th>
                            <th>Total quantity</th>
                            <th>Total spent (PHP)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (summaries.isEmpty()) { %>
                            <tr>
                                <td colspan="4" class="muted">No summary data available.</td>
                            </tr>
                        <% } else { %>
                            <% for (ProductSummary s : summaries) { %>
                                <tr>
                                    <td><%= esc(s.cropName != null ? s.cropName : "Unknown") %></td>
                                    <td><%= s.orderLines %></td>
                                    <td><%= s.totalQuantity %></td>
                                    <td>PHP <%= s.totalAmount != null ? s.totalAmount : BigDecimal.ZERO %></td>
                                </tr>
                            <% } %>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
          
            <!--
            <a class="back" href="clientViewSelf.jsp?<%= clientId != null ? "clientID=" + clientId : "" %>">Back to profile</a>
            -->
            
        </main>
    </body>
</html>
