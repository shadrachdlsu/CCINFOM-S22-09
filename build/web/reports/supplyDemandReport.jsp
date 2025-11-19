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

    private static class SupplyRow {
        String cropName;
        String regionName;
        int totalQty;
        int avgPrice;
    }

    private static class DemandRow {
        String cropName;
        int totalOrdered;
        int totalPrice;
    }

    private static class OptionItem {
        int id;
        String name;
    }

    private static class PriceRow {
        String cropName;
        int avgPrice;
    }
%>
<%
    String regionFilter = request.getParameter("regionID");
    String cropFilter = request.getParameter("crop");
    String startDateParam = request.getParameter("startDate");
    String endDateParam = request.getParameter("endDate");
    List<OptionItem> regions = new ArrayList<>();
    List<SupplyRow> supply = new ArrayList<>();
    List<DemandRow> demand = new ArrayList<>();
    List<PriceRow> prices = new ArrayList<>();
    String error = null;
    java.sql.Date startDate = null;
    java.sql.Date endDate = null;

    try {
        if (startDateParam != null && !startDateParam.trim().isEmpty()) {
            startDate = java.sql.Date.valueOf(startDateParam.trim());
        }
    } catch (IllegalArgumentException ex) {
        error = "Start date is invalid.";
    }
    try {
        if (error == null && endDateParam != null && !endDateParam.trim().isEmpty()) {
            endDate = java.sql.Date.valueOf(endDateParam.trim());
        }
    } catch (IllegalArgumentException ex) {
        error = "End date is invalid.";
    }

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword")) {

            // Regions dropdown
            try (PreparedStatement ps = conn.prepareStatement("SELECT regionID, regionName FROM region ORDER BY regionName");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OptionItem o = new OptionItem();
                    o.id = rs.getInt("regionID");
                    o.name = rs.getString("regionName");
                    regions.add(o);
                }
            }

            // Supply query
            StringBuilder supplySql = new StringBuilder();
            supplySql.append("SELECT cr.cropName, COALESCE(r.regionName, 'Unassigned') AS regionName, ")
                     .append("SUM(ci.stockQuantity) AS totalQty, AVG(ci.price) AS avgPrice ")
                     .append("FROM cropinventory ci ")
                     .append("INNER JOIN crops cr ON ci.cropID = cr.cropID ")
                     .append("LEFT JOIN storage s ON ci.storageID = s.storageID ")
                     .append("LEFT JOIN city c ON s.cityID = c.cityID ")
                     .append("LEFT JOIN region r ON c.regionID = r.regionID ");
            List<Object> supplyParams = new ArrayList<>();
            List<String> whereSupply = new ArrayList<>();
            if (regionFilter != null && !regionFilter.trim().isEmpty()) {
                whereSupply.add("r.regionID = ?");
                supplyParams.add(Integer.parseInt(regionFilter));
            }
            if (cropFilter != null && !cropFilter.trim().isEmpty()) {
                whereSupply.add("cr.cropName LIKE ?");
                supplyParams.add("%" + cropFilter.trim() + "%");
            }
            if (startDate != null) {
                whereSupply.add("ci.depositedDate >= ?");
                supplyParams.add(startDate);
            }
            if (endDate != null) {
                whereSupply.add("ci.depositedDate <= ?");
                supplyParams.add(endDate);
            }
            if (!whereSupply.isEmpty()) {
                supplySql.append("WHERE ").append(String.join(" AND ", whereSupply)).append(" ");
            }
            supplySql.append("GROUP BY cr.cropName, regionName ORDER BY cr.cropName, regionName");

            try (PreparedStatement ps = conn.prepareStatement(supplySql.toString())) {
                for (int i = 0; i < supplyParams.size(); i++) {
                    ps.setObject(i + 1, supplyParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        SupplyRow row = new SupplyRow();
                        row.cropName = rs.getString("cropName");
                        row.regionName = rs.getString("regionName");
                        row.totalQty = rs.getInt("totalQty");
                        row.avgPrice = rs.getInt("avgPrice");
                        supply.add(row);
                    }
                }
            }

            // Demand query (total ordered per crop), filtered by delivery region and crop
            StringBuilder demandSql = new StringBuilder();
            demandSql.append("SELECT cr.cropName, SUM(od.orderQuantity) AS totalQty, SUM(od.orderQuantity * od.orderPrice) AS totalPrice ")
                     .append("FROM orders o ")
                     .append("JOIN orderdetails od ON od.orderID = o.orderID ")
                     .append("JOIN crops cr ON od.cropID = cr.cropID ")
                     .append("LEFT JOIN city c ON o.deliveryCityID = c.cityID ")
                     .append("LEFT JOIN region r ON c.regionID = r.regionID ");
            List<Object> demandParams = new ArrayList<>();
            List<String> whereDemand = new ArrayList<>();
            if (regionFilter != null && !regionFilter.trim().isEmpty()) {
                whereDemand.add("r.regionID = ?");
                demandParams.add(Integer.parseInt(regionFilter));
            }
            if (cropFilter != null && !cropFilter.trim().isEmpty()) {
                whereDemand.add("cr.cropName LIKE ?");
                demandParams.add("%" + cropFilter.trim() + "%");
            }
            if (startDate != null) {
                whereDemand.add("o.orderDate >= ?");
                demandParams.add(startDate);
            }
            if (endDate != null) {
                whereDemand.add("o.orderDate <= ?");
                demandParams.add(endDate);
            }
            if (!whereDemand.isEmpty()) {
                demandSql.append("WHERE ").append(String.join(" AND ", whereDemand)).append(" ");
            }
            demandSql.append("GROUP BY cr.cropName ORDER BY cr.cropName");

            try (PreparedStatement ps = conn.prepareStatement(demandSql.toString())) {
                for (int i = 0; i < demandParams.size(); i++) {
                    ps.setObject(i + 1, demandParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        DemandRow d = new DemandRow();
                        d.cropName = rs.getString("cropName");
                        d.totalOrdered = rs.getInt("totalQty");
                        d.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                        demand.add(d);
                    }
                }
            }
            // Average pricing per crop (filtered)
            StringBuilder priceSql = new StringBuilder();
            priceSql.append("SELECT cr.cropName, AVG(ci.price) AS avgPrice ")
                    .append("FROM cropinventory ci ")
                    .append("INNER JOIN crops cr ON ci.cropID = cr.cropID ")
                    .append("LEFT JOIN storage s ON ci.storageID = s.storageID ")
                    .append("LEFT JOIN city c ON s.cityID = c.cityID ")
                    .append("LEFT JOIN region r ON c.regionID = r.regionID ");
            List<Object> priceParams = new ArrayList<>();
            List<String> wherePrice = new ArrayList<>();
            if (regionFilter != null && !regionFilter.trim().isEmpty()) {
                wherePrice.add("r.regionID = ?");
                priceParams.add(Integer.parseInt(regionFilter));
            }
            if (cropFilter != null && !cropFilter.trim().isEmpty()) {
                wherePrice.add("cr.cropName LIKE ?");
                priceParams.add("%" + cropFilter.trim() + "%");
            }
            if (startDate != null) {
                wherePrice.add("ci.depositedDate >= ?");
                priceParams.add(startDate);
            }
            if (endDate != null) {
                wherePrice.add("ci.depositedDate <= ?");
                priceParams.add(endDate);
            }
            if (!wherePrice.isEmpty()) {
                priceSql.append("WHERE ").append(String.join(" AND ", wherePrice)).append(" ");
            }
            priceSql.append("GROUP BY cr.cropName ORDER BY cr.cropName");

            try (PreparedStatement ps = conn.prepareStatement(priceSql.toString())) {
                for (int i = 0; i < priceParams.size(); i++) {
                    ps.setObject(i + 1, priceParams.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        PriceRow pr = new PriceRow();
                        pr.cropName = rs.getString("cropName");
                        pr.avgPrice = rs.getInt("avgPrice");
                        prices.add(pr);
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
    <title>Supply &amp; Demand Report</title>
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
            width: min(1100px, 100%);
            background: var(--surface);
            border-radius: 20px;
            padding: 2.25rem;
            box-shadow: 0 25px 60px rgba(15, 23, 42, 0.1);
            border: 1px solid var(--border);
        }

        h1 { margin: 0; font-size: 1.9rem; letter-spacing: -0.02em; }
        p.muted { color: var(--muted); margin: 0.4rem 0 1.2rem; }

        table {
            width: 100%;
            border-collapse: collapse;
            margin: 1rem 0;
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
        }
        th, td {
            padding: 0.75rem 0.85rem;
            text-align: left;
            font-size: 0.97rem;
            border-bottom: 1px solid var(--border);
        }
        th { background: rgba(0,0,0,0.03); font-weight: 700; }
        tbody tr:nth-child(odd) td { background: rgba(0,0,0,0.02); }
        .muted { color: var(--muted); }
        a.back { color: var(--accent); text-decoration: none; font-weight: 600; }
    </style>
</head>
<body>
    <main>
        
        <div style="display:flex; align-items:center; gap:1rem; margin-bottom:1rem;">
            <a href="reports.html" style="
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

            <h1 style="margin:0;">Supply &amp; Demand Report</h1>
        </div>
        
        <p class="muted">Filter by region, crop, or date range. Shows inventory by region and total ordered per crop.</p>

        <form method="get" action="supplyDemandReport.jsp" style="display:flex; gap:0.75rem; flex-wrap:wrap; margin-bottom:1rem;">
            <label style="display:flex; flex-direction:column; gap:4px; font-weight:600;">
                Region
                <select name="regionID" style="padding:0.5rem 0.6rem; border-radius:10px; border:1px solid var(--border); min-width:180px;">
                    <option value="">All regions</option>
                    <% for (OptionItem r : regions) { %>
                        <option value="<%= r.id %>" <%= (regionFilter != null && regionFilter.equals(String.valueOf(r.id))) ? "selected" : "" %>><%= esc(r.name) %></option>
                    <% } %>
                </select>
            </label>
            <label style="display:flex; flex-direction:column; gap:4px; font-weight:600;">
                Crop
                <input type="text" name="crop" value="<%= cropFilter != null ? esc(cropFilter) : "" %>" placeholder="e.g. Rice" style="padding:0.5rem 0.6rem; border-radius:10px; border:1px solid var(--border); min-width:180px;">
            </label>
            <label style="display:flex; flex-direction:column; gap:4px; font-weight:600;">
                Start date
                <input type="date" name="startDate" value="<%= startDateParam != null ? esc(startDateParam) : "" %>" style="padding:0.5rem 0.6rem; border-radius:10px; border:1px solid var(--border); min-width:180px;">
            </label>
            <label style="display:flex; flex-direction:column; gap:4px; font-weight:600;">
                End date
                <input type="date" name="endDate" value="<%= endDateParam != null ? esc(endDateParam) : "" %>" style="padding:0.5rem 0.6rem; border-radius:10px; border:1px solid var(--border); min-width:180px;">
            </label>
            <div style="align-self:flex-end;">
                <button type="submit" style="padding:0.6rem 1.1rem; border:none; border-radius:10px; background:var(--accent); color:#fff; font-weight:700; cursor:pointer;">Apply filters</button>
            </div>
        </form>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } else { %>
            <h2>Inventory (by crop & region)</h2>
            <% if (supply.isEmpty()) { %>
                <p class="muted">No inventory data available.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Crop</th>
                            <th>Region</th>
                            <th>Available</th>
                            <th>Average price</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (SupplyRow r : supply) { %>
                            <tr>
                                <td><%= esc(r.cropName) %></td>
                                <td><%= esc(r.regionName) %></td>
                                <td><%= r.totalQty %></td>
                                <td>PHP <%= r.avgPrice %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>

            <h2>Demand per crop (total ordered)</h2>
            <% if (demand.isEmpty()) { %>
                <p class="muted">No demand data available.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Crop</th>
                            <th>Total ordered</th>
                            <th>Total price</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (DemandRow d : demand) { %>
                            <tr>
                                <td><%= esc(d.cropName) %></td>
                                <td><%= d.totalOrdered %></td>
                                <td>PHP <%= d.totalPrice %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>

            <h2>Average pricing</h2>
            <% if (prices.isEmpty()) { %>
                <p class="muted">No pricing data available.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Crop</th>
                            <th>Average price</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (PriceRow pr : prices) { %>
                            <tr>
                                <td><%= esc(pr.cropName) %></td>
                                <td>PHP <%= pr.avgPrice %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        <% } %>

        <a class="back" href="reports.html">Back to reports</a>
    </main>
</body>
</html>
