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

    private static class FleetRow {
        int logisticId;
        String license;
        String vehicleType;
        Integer capacityKg;
        long totalQuantity;
        long shipments;
        BigDecimal freightIncome;
    }
%>
<%
    String error = null;
    List<FleetRow> rows = new ArrayList<>();
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword")) {

            String sql = ""
                + "SELECT l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG, "
                + "COALESCE(SUM(CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN od.orderQuantity ELSE 0 END),0) AS totalQty, "
                + "COALESCE(SUM(CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN od.orderQuantity * od.orderPrice ELSE 0 END),0) AS income, "
                + "COALESCE(COUNT(DISTINCT CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN o.orderID END),0) AS shipments "
                + "FROM Logistics l "
                + "LEFT JOIN VehicleTypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                + "LEFT JOIN orders o ON o.logisticID = l.logisticID "
                + "LEFT JOIN orderstatus os ON os.orderStatusID = o.statusID "
                + "LEFT JOIN orderdetails od ON od.orderID = o.orderID "
                + "GROUP BY l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG "
                + "ORDER BY income DESC, l.logisticID";

            try (PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FleetRow r = new FleetRow();
                    r.logisticId = rs.getInt("logisticID");
                    r.license = rs.getString("licenseplate");
                    r.vehicleType = rs.getString("vehicleTypeName");
                    r.capacityKg = (Integer) rs.getObject("loadlimitKG");
                    r.totalQuantity = rs.getLong("totalQty");
                    r.freightIncome = rs.getBigDecimal("income");
                    r.shipments = rs.getLong("shipments");
                    rows.add(r);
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
    <title>Carrier Logistics &amp; Fleet Utilization</title>
    <style>
        :root {
            font-family: "Segoe UI", system-ui, -apple-system, BlinkMacSystemFont, sans-serif;
            color-scheme: light dark;
            --surface: rgba(255, 255, 255, 0.94);
            --text: #0f172a;
            --muted: #475467;
            --border: rgba(15, 23, 42, 0.12);
        }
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
            width: min(1000px, 100%);
            background: var(--surface);
            border-radius: 20px;
            padding: 2rem;
            box-shadow: 0 24px 50px rgba(15, 23, 42, 0.15);
            border: 1px solid var(--border);
        }
        h1 { margin: 0 0 0.25rem 0; font-size: 1.9rem; letter-spacing: -0.02em; }
        p.muted { margin: 0 0 1rem 0; color: var(--muted); }
        .table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 1rem;
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
        }
        .table th, .table td {
            padding: 0.7rem 0.9rem;
            text-align: left;
            font-size: 0.95rem;
            border-bottom: 1px solid rgba(15, 23, 42, 0.06);
        }
        .table th {
            background: rgba(0,0,0,0.03);
            font-weight: 700;
        }
        .table tbody tr:nth-child(odd) td {
            background: rgba(0, 0, 0, 0.015);
        }
        .pill {
            display: inline-block;
            padding: 0.2rem 0.55rem;
            border-radius: 999px;
            background: rgba(37, 99, 235, 0.1);
            color: #1d4ed8;
            font-weight: 700;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>
    <main>
        <h1>Carrier Logistics &amp; Fleet Utilization</h1>
        <p class="muted">Tracks vehicle utilization, freight income, and shipment volume per carrier.</p>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:700;"><%= esc(error) %></p>
        <% } else { %>
            <table class="table">
                <thead>
                    <tr>
                        <th>Carrier</th>
                        <th>Vehicle type</th>
                        <th>Capacity (kg)</th>
                        <th>Shipments</th>
                        <th>Total qty</th>
                        <th>Freight income (PHP)</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (rows.isEmpty()) { %>
                        <tr><td colspan="8" class="muted">No data available.</td></tr>
                    <% } else { %>
                        <% for (FleetRow r : rows) { %>
                            <tr>
                                <td>#<%= r.logisticId %> <%= esc(r.license != null ? r.license : "") %></td>
                                <td><%= esc(r.vehicleType != null ? r.vehicleType : "Unknown") %></td>
                                <td><%= r.capacityKg != null ? r.capacityKg : 0 %></td>
                                <td><%= r.shipments %></td>
                                <td><%= r.totalQuantity %></td>
                                <td>PHP <%= r.freightIncome != null ? r.freightIncome : BigDecimal.ZERO %></td>
                            </tr>
                        <% } %>
                    <% } %>
                </tbody>
            </table>
        <% } %>
    </main>
</body>
</html>
