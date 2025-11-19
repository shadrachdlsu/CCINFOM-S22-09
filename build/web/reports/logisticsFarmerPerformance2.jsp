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

    private static class FarmerMetric {
        int id;
        String name;
        long shipments;
        long qty;
        BigDecimal revenue;
    }

    private static class LogisticsMetric {
        int id;
        String label;
        String vehicle;
        Integer capacity;
        long shipments;
        long qty;
        BigDecimal income;
    }
%>
<%
    String search = request.getParameter("search");
    String startParam = request.getParameter("start");
    String endParam = request.getParameter("end");
    String farmerSort = request.getParameter("farmerSort");
    String farmerDir = request.getParameter("farmerDir");
    String logisticsSort = request.getParameter("logisticsSort");
    String logisticsDir = request.getParameter("logisticsDir");

    java.sql.Date startDate = null;
    java.sql.Date endDate = null;
    String error = null;

    try {
        if (startParam != null && !startParam.trim().isEmpty()) {
            startDate = java.sql.Date.valueOf(startParam.trim());
        }
        if (endParam != null && !endParam.trim().isEmpty()) {
            endDate = java.sql.Date.valueOf(endParam.trim());
        }
        if (startDate != null && endDate != null && startDate.after(endDate)) {
            error = "Start date cannot be after end date.";
        }
    } catch (IllegalArgumentException ex) {
        error = "Dates must follow YYYY-MM-DD.";
    }

    if (farmerSort == null || farmerSort.isEmpty()) farmerSort = "revenue";
    if (farmerDir == null || !farmerDir.equalsIgnoreCase("asc")) farmerDir = "DESC"; else farmerDir = "ASC";
    if (logisticsSort == null || logisticsSort.isEmpty()) logisticsSort = "income";
    if (logisticsDir == null || !logisticsDir.equalsIgnoreCase("asc")) logisticsDir = "DESC"; else logisticsDir = "ASC";

    List<FarmerMetric> farmers = new ArrayList<>();
    List<LogisticsMetric> logistics = new ArrayList<>();
    BigDecimal farmerTotalRevenue = BigDecimal.ZERO;
    BigDecimal logisticsTotalIncome = BigDecimal.ZERO;

    if (error == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                    "root", "p@ssword")) {

                // Farmer aggregation (completed orders only: statusID 4)
                StringBuilder farmerSql = new StringBuilder();
                farmerSql.append("SELECT f.farmerID, f.name, ")
                         .append("COALESCE(COUNT(DISTINCT CASE WHEN o.statusID = 4 THEN o.orderID END),0) AS shipments, ")
                         .append("COALESCE(SUM(CASE WHEN o.statusID = 4 THEN od.orderQuantity ELSE 0 END),0) AS qty, ")
                         .append("COALESCE(SUM(CASE WHEN o.statusID = 4 THEN od.orderQuantity * od.orderPrice ELSE 0 END),0) AS revenue ")
                         .append("FROM orderdetails od ")
                         .append("JOIN orders o ON o.orderID = od.orderID ")
                         .append("JOIN farmers f ON f.farmerID = od.farmerID ");

                List<Object> farmerParams = new ArrayList<>();
                List<String> farmerWhere = new ArrayList<>();
                if (startDate != null) { farmerWhere.add("o.orderDate >= ?"); farmerParams.add(startDate); }
                if (endDate != null) { farmerWhere.add("o.orderDate <= ?"); farmerParams.add(endDate); }
                if (search != null && !search.trim().isEmpty()) {
                    farmerWhere.add("LOWER(f.name) LIKE ?");
                    farmerParams.add("%" + search.trim().toLowerCase() + "%");
                }
                if (!farmerWhere.isEmpty()) {
                    farmerSql.append("WHERE ").append(String.join(" AND ", farmerWhere)).append(" ");
                }
                farmerSql.append("GROUP BY f.farmerID, f.name ");

                String farmerOrderColumn = "revenue";
                if ("qty".equalsIgnoreCase(farmerSort)) farmerOrderColumn = "qty";
                else if ("shipments".equalsIgnoreCase(farmerSort)) farmerOrderColumn = "shipments";
                farmerSql.append("ORDER BY ").append(farmerOrderColumn).append(" ").append(farmerDir)
                         .append(", revenue DESC");

                try (PreparedStatement ps = conn.prepareStatement(farmerSql.toString())) {
                    int idx = 1;
                    for (Object param : farmerParams) {
                        if (param instanceof java.sql.Date) ps.setDate(idx++, (java.sql.Date)param);
                        else ps.setString(idx++, param.toString());
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            FarmerMetric fm = new FarmerMetric();
                            fm.id = rs.getInt("farmerID");
                            fm.name = rs.getString("name");
                            fm.shipments = rs.getLong("shipments");
                            fm.qty = rs.getLong("qty");
                            fm.revenue = rs.getBigDecimal("revenue");
                            farmers.add(fm);
                            if (fm.revenue != null) farmerTotalRevenue = farmerTotalRevenue.add(fm.revenue);
                        }
                    }
                }

                // Logistics aggregation
                StringBuilder logisticsSql = new StringBuilder();
                logisticsSql.append("SELECT l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG, ")
                            .append("COALESCE(COUNT(DISTINCT CASE WHEN o.statusID = 4 THEN o.orderID END),0) AS shipments, ")
                            .append("COALESCE(SUM(CASE WHEN o.statusID = 4 THEN od.orderQuantity ELSE 0 END),0) AS qty, ")
                            .append("COALESCE(SUM(CASE WHEN o.statusID = 4 THEN od.orderQuantity * od.orderPrice ELSE 0 END),0) AS income ")
                            .append("FROM Logistics l ")
                            .append("LEFT JOIN orders o ON o.logisticID = l.logisticID ")
                            .append("LEFT JOIN orderdetails od ON od.orderID = o.orderID ")
                            .append("LEFT JOIN VehicleTypes vt ON vt.vehicleTypeID = l.vehicleTypeID ");

                List<Object> logisticsParams = new ArrayList<>();
                List<String> logisticsWhere = new ArrayList<>();
                if (startDate != null) { logisticsWhere.add("o.orderDate >= ?"); logisticsParams.add(startDate); }
                if (endDate != null) { logisticsWhere.add("o.orderDate <= ?"); logisticsParams.add(endDate); }
                if (search != null && !search.trim().isEmpty()) {
                    logisticsWhere.add("(LOWER(l.licenseplate) LIKE ? OR LOWER(l.contactPerson) LIKE ?)");
                    logisticsParams.add("%" + search.trim().toLowerCase() + "%");
                    logisticsParams.add("%" + search.trim().toLowerCase() + "%");
                }
                if (!logisticsWhere.isEmpty()) {
                    logisticsSql.append("WHERE ").append(String.join(" AND ", logisticsWhere)).append(" ");
                }
                logisticsSql.append("GROUP BY l.logisticID, l.licenseplate, vt.vehicleTypeName, vt.loadlimitKG ");

                String logisticsOrderColumn = "income";
                if ("qty".equalsIgnoreCase(logisticsSort)) logisticsOrderColumn = "qty";
                else if ("shipments".equalsIgnoreCase(logisticsSort)) logisticsOrderColumn = "shipments";
                logisticsSql.append("ORDER BY ").append(logisticsOrderColumn).append(" ").append(logisticsDir)
                            .append(", income DESC");

                try (PreparedStatement ps = conn.prepareStatement(logisticsSql.toString())) {
                    int idx = 1;
                    for (Object param : logisticsParams) {
                        if (param instanceof java.sql.Date) ps.setDate(idx++, (java.sql.Date)param);
                        else ps.setString(idx++, param.toString());
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            LogisticsMetric lm = new LogisticsMetric();
                            lm.id = rs.getInt("logisticID");
                            lm.label = rs.getString("licenseplate");
                            lm.vehicle = rs.getString("vehicleTypeName");
                            lm.capacity = (Integer) rs.getObject("loadlimitKG");
                            lm.shipments = rs.getLong("shipments");
                            lm.qty = rs.getLong("qty");
                            lm.income = rs.getBigDecimal("income");
                            logistics.add(lm);
                            if (lm.income != null) logisticsTotalIncome = logisticsTotalIncome.add(lm.income);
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
    <title>Farmer &amp; Logistics Performance v2</title>
    <style>
        :root {
            font-family: "Inter", "Segoe UI", system-ui, sans-serif;
            --bg: #eff4ff;
            --card: #fff;
            --text: #0f172a;
            --muted: #6b7280;
            --accent: #1d4ed8;
            --border: rgba(15, 23, 42, 0.08);
        }
        body {
            margin:0;
            min-height:100vh;
            display:flex;
            justify-content:center;
            background:var(--bg);
            padding:2rem;
            color:var(--text);
        }
        main {
            width:min(960px, 100%);
            background:var(--card);
            border-radius:18px;
            padding:1.9rem 2rem;
            box-shadow:0 30px 70px rgba(15,23,42,0.15);
            border:1px solid var(--border);
        }
        h1 { margin:0; font-size:1.6rem; letter-spacing:-0.01em; }
        p.muted { color:var(--muted); margin:0.35rem 0 1rem; }
        header { display:flex; align-items:center; gap:0.7rem; margin-bottom:1rem; }
        header a {
            display:inline-flex;
            align-items:center;
            justify-content:center;
            width:36px;
            height:36px;
            border-radius:10px;
            background:var(--accent);
            color:#fff;
            text-decoration:none;
            font-weight:700;
        }
        form.filters {
            display:flex;
            gap:0.65rem;
            flex-wrap:wrap;
            margin-bottom:1rem;
            align-items:flex-start;
        }
        form.filters label {
            flex:1 1 220px;
            display:flex;
            flex-direction:column;
            gap:0.35rem;
            font-weight:600;
        }
        form.filters input {
            padding:0.55rem 0.6rem;
            border-radius:12px;
            border:1px solid var(--border);
        }
        form.filters button, form.filters a.reset {
            padding:0.55rem 1rem;
            border-radius:10px;
            border:none;
            background:var(--accent);
            color:#fff;
            font-weight:600;
            cursor:pointer;
            text-decoration:none;
        }
        form.filters a.reset {
            background:#e2e8f0;
            color:var(--text);
            border:1px solid var(--border);
        }
        .summary {
            display:grid;
            grid-template-columns: repeat(auto-fit,minmax(220px,1fr));
            gap:0.8rem;
            margin:1rem 0 1.2rem;
        }
        .summary article {
            border:1px solid var(--border);
            border-radius:14px;
            padding:0.85rem 1rem;
            background:rgba(37,99,235,0.03);
        }
        .summary span.label {
            text-transform:uppercase;
            font-size:0.75rem;
            color:var(--muted);
            letter-spacing:0.08em;
        }
        .summary strong {
            display:block;
            font-size:1.55rem;
            margin-top:0.4rem;
        }
        h2 {
            margin:1.5rem 0 0.6rem;
            font-size:1.2rem;
        }
        table {
            width:100%;
            border-collapse:collapse;
            border:1px solid var(--border);
            border-radius:12px;
            overflow:hidden;
        }
        th, td {
            padding:0.65rem 0.75rem;
            border-bottom:1px solid var(--border);
            font-size:0.9rem;
            text-align:left;
        }
        th {
            background:#f8fafc;
            font-weight:700;
        }
        tbody tr:nth-child(odd) td { background:rgba(0,0,0,0.02); }
        form.sorter {
            display:flex;
            gap:0.55rem;
            align-items:flex-end;
            flex-wrap:wrap;
            margin:0.7rem 0 1rem;
            border:1px dashed var(--border);
            padding:0.6rem;
            border-radius:12px;
        }
        form.sorter label {
            display:flex;
            flex-direction:column;
            gap:0.25rem;
            font-weight:600;
        }
        form.sorter select {
            padding:0.4rem 0.6rem;
            border-radius:9px;
            border:1px solid var(--border);
        }
        form.sorter button {
            padding:0.5rem 0.9rem;
            border:none;
            border-radius:9px;
            background:var(--accent);
            color:#fff;
            font-weight:600;
            cursor:pointer;
        }
        .muted { color:var(--muted); }
        a.back-link {
            display:inline-flex;
            margin-top:1.5rem;
            text-decoration:none;
            color:#fff;
            background:var(--accent);
            border-radius:10px;
            padding:0.6rem 1rem;
            font-weight:600;
        }
    </style>
</head>
<body>
    <main>
        <header>
            <a href="reports.html">&lt;</a>
            <div>
                <h1>Farmer &amp; Logistics Performance v2</h1>
                <p class="muted">Fresh look at completed farmer revenue and freight earnings.</p>
            </div>
        </header>

        <form class="filters" method="get" action="logisticsFarmerPerformance2.jsp">
            <label>
                Search
                <input type="text" name="search" value="<%= esc(search != null ? search : "") %>" placeholder="Farmer, carrier, plate">
            </label>
            <label>
                Start date
                <input type="date" name="start" value="<%= esc(startParam != null ? startParam : "") %>">
            </label>
            <label>
                End date
                <input type="date" name="end" value="<%= esc(endParam != null ? endParam : "") %>">
            </label>
            <div style="flex:1 1 220px; min-width:200px;">
                <button type="submit" style="width:100%;">Apply</button>
                <br>
                <a class="reset" style="margin-top:0.4rem; display:block; text-align:center;" href="logisticsFarmerPerformance2.jsp">Reset</a>
            </div>
        </form>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } %>

        <div class="summary">
            <article>
                <span class="label">Farmer revenue</span>
                <strong>PHP <%= farmerTotalRevenue %></strong>
                <p class="muted"><%= farmers.size() %> farmers included</p>
            </article>
            <article>
                <span class="label">Logistics income</span>
                <strong>PHP <%= logisticsTotalIncome %></strong>
                <p class="muted"><%= logistics.size() %> carriers included</p>
            </article>
        </div>

        <h2>Farmer contribution</h2>
        <% if (farmers.isEmpty()) { %>
            <p class="muted">No farmer data for this range.</p>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Farmer</th>
                        <th>Shipments</th>
                        <th>Quantity (kg)</th>
                        <th>Revenue (PHP)</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (FarmerMetric fm : farmers) { %>
                        <tr>
                            <td>#<%= fm.id %> <%= esc(fm.name) %></td>
                            <td><%= fm.shipments %></td>
                            <td><%= fm.qty %></td>
                            <td>PHP <%= fm.revenue != null ? fm.revenue : BigDecimal.ZERO %></td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
            <form class="sorter" method="get" action="logisticsFarmerPerformance2.jsp">
                <input type="hidden" name="search" value="<%= esc(search != null ? search : "") %>">
                <input type="hidden" name="start" value="<%= esc(startParam != null ? startParam : "") %>">
                <input type="hidden" name="end" value="<%= esc(endParam != null ? endParam : "") %>">
                <input type="hidden" name="logisticsSort" value="<%= esc(logisticsSort) %>">
                <input type="hidden" name="logisticsDir" value="<%= esc(logisticsDir) %>">
                <label>
                    Sort by
                    <select name="farmerSort">
                        <option value="revenue" <%= "revenue".equalsIgnoreCase(farmerSort) ? "selected" : "" %>>Revenue</option>
                        <option value="qty" <%= "qty".equalsIgnoreCase(farmerSort) ? "selected" : "" %>>Quantity</option>
                        <option value="shipments" <%= "shipments".equalsIgnoreCase(farmerSort) ? "selected" : "" %>>Shipments</option>
                    </select>
                </label>
                <label>
                    Order
                    <select name="farmerDir">
                        <option value="desc" <%= "DESC".equalsIgnoreCase(farmerDir) ? "selected" : "" %>>Descending</option>
                        <option value="asc" <%= "ASC".equalsIgnoreCase(farmerDir) ? "selected" : "" %>>Ascending</option>
                    </select>
                </label>
                <button type="submit">Apply farmer sort</button>
            </form>
        <% } %>

        <h2>Logistics performance</h2>
        <% if (logistics.isEmpty()) { %>
            <p class="muted">No logistics data for this range.</p>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Carrier</th>
                        <th>Vehicle</th>
                        <th>Capacity (kg)</th>
                        <th>Shipments</th>
                        <th>Quantity (kg)</th>
                        <th>Income (PHP)</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (LogisticsMetric lm : logistics) { %>
                        <tr>
                            <td>#<%= lm.id %> <%= esc(lm.label != null ? lm.label : "N/A") %></td>
                            <td><%= esc(lm.vehicle != null ? lm.vehicle : "Unknown") %></td>
                            <td><%= lm.capacity != null ? lm.capacity : 0 %></td>
                            <td><%= lm.shipments %></td>
                            <td><%= lm.qty %></td>
                            <td>PHP <%= lm.income != null ? lm.income : BigDecimal.ZERO %></td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
            <form class="sorter" method="get" action="logisticsFarmerPerformance2.jsp">
                <input type="hidden" name="search" value="<%= esc(search != null ? search : "") %>">
                <input type="hidden" name="start" value="<%= esc(startParam != null ? startParam : "") %>">
                <input type="hidden" name="end" value="<%= esc(endParam != null ? endParam : "") %>">
                <input type="hidden" name="farmerSort" value="<%= esc(farmerSort) %>">
                <input type="hidden" name="farmerDir" value="<%= esc(farmerDir) %>">
                <label>
                    Sort by
                    <select name="logisticsSort">
                        <option value="income" <%= "income".equalsIgnoreCase(logisticsSort) ? "selected" : "" %>>Income</option>
                        <option value="qty" <%= "qty".equalsIgnoreCase(logisticsSort) ? "selected" : "" %>>Quantity</option>
                        <option value="shipments" <%= "shipments".equalsIgnoreCase(logisticsSort) ? "selected" : "" %>>Shipments</option>
                    </select>
                </label>
                <label>
                    Order
                    <select name="logisticsDir">
                        <option value="desc" <%= "DESC".equalsIgnoreCase(logisticsDir) ? "selected" : "" %>>Descending</option>
                        <option value="asc" <%= "ASC".equalsIgnoreCase(logisticsDir) ? "selected" : "" %>>Ascending</option>
                    </select>
                </label>
                <button type="submit">Apply logistics sort</button>
            </form>
        <% } %>

        <a class="back-link" href="reports.html">Back to reports</a>
    </main>
</body>
</html>
