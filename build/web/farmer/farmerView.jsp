<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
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

    private String jsonEsc(String value) {
        if (value == null) {
            return "";
        }
        return value
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\r", " ")
            .replace("\n", " ");
    }

    private static class OrderItem {
        long orderDetailId;
        long orderId;
        java.sql.Date orderDate;
        String cropName;
        int quantity;
        int price;
        int lineTotal;
        String statusName;
        String farmerPaid;
    }
%>
<% 
    String farmerIdParam = request.getParameter("farmerID");
    Integer farmerId = null;
    String farmerName = null;
    String farmerError = null;
    String actionMessage = null;
    String filterError = null;

    String searchTerm = request.getParameter("search");
    String unpaidOnlyParam = request.getParameter("unpaidOnly");
    String startDateParam = request.getParameter("startDate");
    String endDateParam = request.getParameter("endDate");
    boolean unpaidOnly = "1".equals(unpaidOnlyParam);
    java.sql.Date startDateFilter = null;
    java.sql.Date endDateFilter = null;

    try {
        if (startDateParam != null && !startDateParam.trim().isEmpty()) {
            startDateFilter = java.sql.Date.valueOf(startDateParam.trim());
        }
        if (endDateParam != null && !endDateParam.trim().isEmpty()) {
            endDateFilter = java.sql.Date.valueOf(endDateParam.trim());
        }
        if (startDateFilter != null && endDateFilter != null && startDateFilter.after(endDateFilter)) {
            filterError = "Start date cannot be after end date.";
            startDateFilter = null;
            endDateFilter = null;
        }
    } catch (IllegalArgumentException ex) {
        filterError = "Dates must use the YYYY-MM-DD format.";
        startDateFilter = null;
        endDateFilter = null;
    }

    try {
        farmerId = Integer.parseInt(farmerIdParam != null ? farmerIdParam.trim() : "");
        Class.forName("com.mysql.cj.jdbc.Driver");
        String farmerSql = "SELECT name, status FROM Farmers WHERE farmerID = ?";
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword");
             PreparedStatement ps = conn.prepareStatement(farmerSql)) {
            ps.setInt(1, farmerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int status = rs.getInt("status");
                    if (status == 1) {
                        farmerName = rs.getString("name");
                    } else {
                        farmerError = "Farmer is inactive.";
                    }
                } else {
                    farmerError = "Farmer not found.";
                }
            }
        }
    } catch (NumberFormatException ex) {
        farmerError = "Farmer ID must be numeric.";
    } catch (Exception ex) {
        farmerError = ex.getMessage();
    }

    // Claim unpaid line
    String claimDetailParam = request.getParameter("claimDetailID");
    if (claimDetailParam != null && farmerId != null && farmerError == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String updateSql = "UPDATE orderdetails SET farmerPaid = 'Yes' WHERE orderCropsID = ? AND farmerID = ?";
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setLong(1, Long.parseLong(claimDetailParam));
                ps.setInt(2, farmerId);
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    actionMessage = "Line marked as claimed.";
                } else {
                    actionMessage = "No line updated. It may already be claimed.";
                }
            }
        } catch (Exception ex) {
            actionMessage = "Claim failed: " + ex.getMessage();
        }
    }

    List<OrderItem> orderItems = new ArrayList<>();
    String error = null;

    try {
        if (farmerId != null && farmerError == null) {
            Class.forName("com.mysql.cj.jdbc.Driver");
            StringBuilder ordersSql = new StringBuilder(
                "SELECT od.orderCropsID, o.orderID, o.orderDate, os.orderStatusName, "
              + "od.orderQuantity, od.orderPrice, od.farmerPaid, cr.cropName "
              + "FROM orders o "
              + "JOIN orderdetails od ON od.orderID = o.orderID "
              + "LEFT JOIN orderstatus os ON os.orderStatusID = o.statusID "
              + "LEFT JOIN crops cr ON od.cropID = cr.cropID "
              + "WHERE od.farmerID = ? "
            );

            List<Object> params = new ArrayList<>();
            params.add(farmerId);

            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                String like = "%" + searchTerm.trim().toLowerCase() + "%";
                ordersSql.append("AND (LOWER(cr.cropName) LIKE ? OR LOWER(os.orderStatusName) LIKE ? OR CAST(o.orderID AS CHAR) LIKE ?) ");
                params.add(like);
                params.add(like);
                params.add(like);
            }

            if (unpaidOnly) {
                ordersSql.append("AND (od.farmerPaid IS NULL OR LOWER(od.farmerPaid) <> 'yes') ");
            }

            if (filterError == null && startDateFilter != null) {
                ordersSql.append("AND o.orderDate >= ? ");
                params.add(startDateFilter);
            }
            if (filterError == null && endDateFilter != null) {
                ordersSql.append("AND o.orderDate <= ? ");
                params.add(endDateFilter);
            }

            ordersSql.append("ORDER BY o.orderDate DESC, o.orderID DESC");

            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(ordersSql.toString())) {
                int idx = 1;
                for (Object param : params) {
                    if (param instanceof Integer) {
                        ps.setInt(idx++, (Integer) param);
                    } else if (param instanceof java.sql.Date) {
                        ps.setDate(idx++, (java.sql.Date) param);
                    } else {
                        ps.setString(idx++, param.toString());
                    }
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderItem item = new OrderItem();
                        item.orderDetailId = rs.getLong("orderCropsID");
                        item.orderId = rs.getLong("orderID");
                        item.orderDate = rs.getDate("orderDate");
                        item.cropName = rs.getString("cropName");
                        item.quantity = rs.getInt("orderQuantity");
                        item.price = rs.getInt("orderPrice");
                        item.lineTotal = item.quantity * item.price;
                        item.statusName = rs.getString("orderStatusName");
                        item.farmerPaid = rs.getString("farmerPaid");
                        orderItems.add(item);
                    }
                }
            }
        }
    } catch (Exception ex) {
        error = ex.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Farmer Orders</title>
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
                width: min(720px, 100%);
                background: var(--surface);
                border-radius: 20px;
                padding: 2.4rem 2rem;
                box-shadow: 0 25px 60px rgba(15, 23, 42, 0.15);
                border: 1px solid var(--border);
            }

            h1 { margin: 0; font-size: 1.7rem; letter-spacing: -0.02em; }
            p { color: var(--muted); margin: 0.8rem 0 1.6rem; }

            .inventory-table {
                width: 100%;
                border-collapse: collapse;
                border-spacing: 0;
                background: var(--surface);
                border-radius: 12px;
                overflow: hidden;
                border: 1px solid var(--border);
            }

            .inventory-table th,
            .inventory-table td {
                padding: 0.75rem 0.85rem;
                text-align: left;
                font-size: 0.97rem;
            }

            .inventory-table th {
                background: rgba(0, 0, 0, 0.03);
                font-weight: 700;
                letter-spacing: -0.01em;
            }

            .inventory-table tbody tr:nth-child(odd) td {
                background: rgba(0, 0, 0, 0.02);
            }

            .link-button {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
                padding: 0.65rem 1.25rem;
                border-radius: 999px;
                border: 1px solid var(--border);
                background: var(--accent);
                color: #fff;
                font-weight: 600;
                text-decoration: none;
                box-shadow: 0 12px 24px rgba(37, 99, 235, 0.18);
                transition: transform 150ms ease;
            }

            .link-button:active { transform: translateY(1px); }

            .filters {
                display: grid;
                gap: 0.8rem;
                grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
                background: rgba(0,0,0,0.02);
                border: 1px solid var(--border);
                padding: 0.75rem;
                border-radius: 12px;
                margin-bottom: 1rem;
            }

            .filters label {
                display: block;
                font-weight: 700;
                margin-bottom: 0.35rem;
                color: var(--text);
            }

            .filters input[type="text"],
            .filters input[type="date"] {
                width: 100%;
                padding: 0.65rem 0.85rem;
                border-radius: 10px;
                border: 1px solid var(--border);
                min-height: 44px;
            }

            .filters .checkbox {
                display: flex;
                align-items: center;
                gap: 0.5rem;
                font-weight: 700;
                margin-top: 0.4rem;
            }

            .filters .actions {
                display: flex;
                align-items: flex-end;
                gap: 0.6rem;
                flex-wrap: wrap;
            }

            .filters button,
            .filters a.button {
                padding: 0.55rem 0.95rem;
                border-radius: 10px;
                border: 1px solid var(--border);
                background: var(--accent);
                color: #fff;
                font-weight: 700;
                cursor: pointer;
                text-decoration: none;
            }

            .filters a.button.secondary {
                background: #e2e8f0;
                color: #0f172a;
            }

            .error-text { color:#b91c1c; font-weight:700; }
        </style>
    </head>
    <body>
        <main>
            <div style="display:flex;align-items:center;gap:1rem;margin-bottom:0.75rem;">
                <a href="farmerLogin.html" style="
                    display:inline-flex;
                    align-items:center;
                    justify-content:center;
                    width:42px;
                    height:42px;
                    border-radius:10px;
                    background:#2563eb;
                    color:#fff;
                    text-decoration:none;
                    font-weight:700;
                    font-size:1.3rem;
                ">&lt;</a>
                <h1 style="margin:0;">Available crops</h1>
            </div>
            <p style="display:flex;align-items:center;gap:0.75rem;flex-wrap:wrap;">
                <% if (farmerName != null) { %>
                    <span>Welcome, <strong><%= esc(farmerName) %></strong> (ID: <%= farmerId %>)</span>
                <% } else if (farmerError != null) { %>
                    <span style="color:#b91c1c;font-weight:600;"><%= esc(farmerError) %></span>
                <% } else { %>
                    <span>Welcome, farmer.</span>
                <% } %>
            <%
            String selfRef = "farmerViewSelf.jsp" + (farmerId != null ? "?farmerID=" + farmerId : "");
            %>
            <a class="link-button" href=<%= selfRef %>>Profile view</a>
        </p>

        <% if (actionMessage != null) { %>
            <p style="color:#166534;font-weight:700;"><%= esc(actionMessage) %></p>
        <% } %>
        <% if (filterError != null) { %>
            <p class="error-text"><%= esc(filterError) %></p>
        <% } %>

        <% if (farmerId != null && farmerError == null) { %>
            <form class="filters" method="get" action="farmerView.jsp">
                <input type="hidden" name="farmerID" value="<%= farmerId %>">
                <div>
                    <label for="search">Search (crop/status/order)</label>
                    <input type="text" id="search" name="search" value="<%= esc(searchTerm) %>" placeholder="e.g. corn, delivered, 1024">
                </div>
                <div>
                    <label for="startDate">Start date</label>
                    <input type="date" id="startDate" name="startDate" value="<%= esc(startDateParam) %>">
                </div>
                <div>
                    <label for="endDate">End date</label>
                    <input type="date" id="endDate" name="endDate" value="<%= esc(endDateParam) %>">
                </div>
                <div class="checkbox">
                    <input type="checkbox" id="unpaidOnly" name="unpaidOnly" value="1" <%= unpaidOnly ? "checked" : "" %>>
                    <label for="unpaidOnly" style="margin:0;">Show unpaid only</label>
                </div>
                <div class="actions">
                    <button type="submit">Apply</button>
                    <a class="button secondary" href="farmerView.jsp?farmerID=<%= farmerId %>">Clear</a>
                </div>
            </form>
        <% } %>

            <% if (error != null) { %>
                <p style="color:#b91c1c;font-weight:600;">Error loading orders: <%= esc(error) %></p>
            <% } else if (orderItems.isEmpty()) { %>
                <p class="muted">No orders found for this farmer.</p>
            <% } else { %>
                <table class="inventory-table">
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Crop</th>
                            <th>Qty</th>
                            <th>Price</th>
                            <th>Line total</th>
                            <th>Status</th>
                            <th>Farmer paid</th>
                            <th>Claim</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderItem item : orderItems) { %>
                            <tr>
                                <td>#<%= item.orderId %></td>
                                <td><%= item.orderDate != null ? esc(item.orderDate.toString()) : "N/A" %></td>
                                <td><%= esc(item.cropName != null ? item.cropName : "N/A") %></td>
                                <td><%= item.quantity %></td>
                                <td>PHP <%= item.price %></td>
                                <td>PHP <%= item.lineTotal %></td>
                                <td><%= esc(item.statusName != null ? item.statusName : "Unknown") %></td>
                                <td><%= "yes".equalsIgnoreCase(item.farmerPaid) ? "Yes" : "No" %></td>
                                <td>
                                    <% if (!"yes".equalsIgnoreCase(item.farmerPaid)) { %>
                                        <form method="post" action="farmerView.jsp" style="margin:0;">
                                            <input type="hidden" name="farmerID" value="<%= farmerId != null ? farmerId : "" %>">
                                            <input type="hidden" name="claimDetailID" value="<%= item.orderDetailId %>">
                                            <button type="submit" style="padding:0.25rem 0.6rem;border:1px solid var(--border);border-radius:8px;background:#16a34a;color:#fff;cursor:pointer;">Claim</button>
                                        </form>
                                    <% } else { %>
                                        <span style="color:#16a34a;font-weight:700;">Already paid</span>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </main>
    </body>
</html>
