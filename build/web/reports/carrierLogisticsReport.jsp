<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.time.*" %>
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

    String searchTerm = request.getParameter("search");
    String startDateParam = request.getParameter("startDate");
    String endDateParam = request.getParameter("endDate");
    String filterError = null;
    Timestamp startTs = null;
    Timestamp endTs = null;

    try {
        LocalDate sd = null, ed = null;
        if (startDateParam != null && !startDateParam.trim().isEmpty()) {
            sd = LocalDate.parse(startDateParam.trim());
        }
        if (endDateParam != null && !endDateParam.trim().isEmpty()) {
            ed = LocalDate.parse(endDateParam.trim());
        }
        if (sd != null && ed != null && sd.isAfter(ed)) {
            filterError = "Start date cannot be after end date.";
        } else {
            LocalTime st = LocalTime.MIN;
            LocalTime et = LocalTime.MAX;
            if (sd != null) startTs = Timestamp.valueOf(sd.atTime(st));
            if (ed != null) endTs = Timestamp.valueOf(ed.atTime(et));
        }
    } catch (Exception ex) {
        filterError = "Invalid date or time format.";
    }

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword")) {

            StringBuilder orderJoin = new StringBuilder("LEFT JOIN orders o ON o.logisticID = l.logisticID ");
            List<Object> params = new ArrayList<>();

            if (filterError == null && startTs != null) {
                orderJoin.append("AND o.orderDate >= ? ");
                params.add(startTs);
            }
            if (filterError == null && endTs != null) {
                orderJoin.append("AND o.orderDate <= ? ");
                params.add(endTs);
            }

            StringBuilder where = new StringBuilder("WHERE 1=1 ");
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                String like = "%" + searchTerm.trim().toLowerCase() + "%";
                where.append("AND (LOWER(l.licenseplate) LIKE ? OR LOWER(vt.vehicleTypeName) LIKE ? OR CAST(l.logisticID AS CHAR) LIKE ?) ");
                params.add(like);
                params.add(like);
                params.add(like);
            }

            String sql = ""
                + "SELECT l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG, "
                + "COALESCE(SUM(CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN od.orderQuantity ELSE 0 END),0) AS totalQty, "
                + "COALESCE(SUM(CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN od.orderQuantity * od.orderPrice ELSE 0 END),0) AS income, "
                + "COALESCE(COUNT(DISTINCT CASE WHEN LOWER(os.orderStatusName) <> 'cancelled' THEN o.orderID END),0) AS shipments "
                + "FROM Logistics l "
                + "LEFT JOIN VehicleTypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                + orderJoin.toString()
                + "LEFT JOIN orderstatus os ON os.orderStatusID = o.statusID "
                + "LEFT JOIN orderdetails od ON od.orderID = o.orderID "
                + where.toString()
                + "GROUP BY l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG "
                + "HAVING shipments > 0 OR income > 0 "
                + "ORDER BY income DESC, l.logisticID";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int idx = 1;
                for (Object param : params) {
                    if (param instanceof Timestamp) {
                        ps.setTimestamp(idx++, (Timestamp)param);
                    } else {
                        ps.setString(idx++, param.toString());
                    }
                }
                try (ResultSet rs = ps.executeQuery()) {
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
        form.filters {
            display:grid;
            gap:1.2rem;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            padding:1rem;
            border:1px solid var(--border);
            border-radius:18px;
            background: rgba(0,0,0,0.04);
            margin: 0 0 1rem 0;
            align-items: end;
        }
        form.filters .field { display:flex; flex-direction:column; gap:0.35rem; }
        form.filters label { display:block; font-weight:800; font-size:18px; margin-bottom:0.05rem; }
        form.filters input {
            width:100%;
            padding:0.75rem 0.9rem;
            border-radius:20px;
            border:1px solid #202020;
            background:#2f2f32;
            color:#f8fafc;
            min-height: 52px;
            font-size:16px;
        }
        form.filters input::placeholder { color:#9ca3af; }
        .filters .full-row { grid-column: 1 / -1; }
        form.filters .actions {
            display:flex;
            flex-direction:column;
            gap:0.6rem;
            align-items:flex-start;
            padding-top:0.2rem;
        }
        form.filters button, form.filters a.button {
            padding:0.6rem 1.1rem;
            border-radius:16px;
            border:1px solid #1d4ed8;
            background:#2563eb;
            color:#fff;
            font-weight:700;
            cursor:pointer;
            text-decoration:none;
            min-height: 46px;
            display:inline-flex;
            align-items:center;
            justify-content:center;
            font-size:16px;
        }
        form.filters a.button.secondary { background:#e2e8f0; color:#0f172a; border-color:#cbd5e1; }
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

        <% if (filterError != null) { %>
            <p style="color:#b91c1c;font-weight:700;"><%= esc(filterError) %></p>
        <% } %>

        <form class="filters" method="get" action="carrierLogisticsReport.jsp">
            <div class="field">
                <label for="search">Search (carrier/vehicle/id)</label>
                <input type="text" id="search" name="search" value="<%= esc(searchTerm) %>" placeholder="e.g. ABC-123, van, 5">
            </div>

            <div class="field">
                <label for="startDate">Start date</label>
                <input type="date" id="startDate" name="startDate" value="<%= esc(startDateParam) %>">
            </div>

            <div class="field">
                <label for="endDate">End date</label>
                <input type="date" id="endDate" name="endDate" value="<%= esc(endDateParam) %>">
            </div>

            <div class="actions-row">
                <button type="submit" class="btn-primary">Apply</button>

                <a class="btn-secondary" href="carrierLogisticsReport.jsp">Clear</a>

                <button type="button" class="btn-primary" onclick="window.print()">Print table</button>
            </div>
        </form>


        <% if ((startDateParam != null && !startDateParam.trim().isEmpty()) || (endDateParam != null && !endDateParam.trim().isEmpty())) { %>
            <p class="muted" style="margin-bottom:0.8rem;">Range: <%= esc(startDateParam != null ? startDateParam : "") %> to <%= esc(endDateParam != null ? endDateParam : "") %></p>
        <% } %>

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
