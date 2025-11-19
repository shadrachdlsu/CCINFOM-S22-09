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

    private static class OptionItem {
        int id;
        String name;
    }

    private static class RegionRow {
        int regionId;
        String regionName;
        List<String> clients = new ArrayList<>();
        List<String> farmers = new ArrayList<>();
        List<String> storages = new ArrayList<>();
        List<String> logistics = new ArrayList<>();
    }
%>
<%
    String regionFilterParam = request.getParameter("regionID");
    Integer regionFilterId = null;
    String error = null;

    if (regionFilterParam != null && !regionFilterParam.trim().isEmpty()) {
        try {
            regionFilterId = Integer.parseInt(regionFilterParam.trim());
        } catch (NumberFormatException ex) {
            error = "Region filter must be numeric.";
        }
    }

    List<OptionItem> regions = new ArrayList<>();
    LinkedHashMap<Integer, RegionRow> regionData = new LinkedHashMap<>();
    boolean regionFilterFound = (regionFilterId == null);

    if (error == null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword")) {

                try (PreparedStatement ps = conn.prepareStatement("SELECT regionID, regionName FROM region ORDER BY regionName");
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OptionItem opt = new OptionItem();
                        opt.id = rs.getInt("regionID");
                        opt.name = rs.getString("regionName");
                        regions.add(opt);

                        if (regionFilterId == null || regionFilterId.equals(opt.id)) {
                            RegionRow row = new RegionRow();
                            row.regionId = opt.id;
                            row.regionName = opt.name;
                            regionData.put(opt.id, row);
                            if (regionFilterId != null) {
                                regionFilterFound = true;
                            }
                        }
                    }
                }

                if (!regionFilterFound) {
                    error = "Selected region was not found.";
                }

                if (error == null) {
                    StringBuilder clientSql = new StringBuilder();
                    clientSql.append("SELECT ci.regionID, r.regionName, c.name ")
                             .append("FROM Clients c ")
                             .append("INNER JOIN City ci ON c.cityID = ci.cityID ")
                             .append("INNER JOIN region r ON ci.regionID = r.regionID ");
                    List<Object> clientParams = new ArrayList<>();
                    if (regionFilterId != null) {
                        clientSql.append("WHERE ci.regionID = ? ");
                        clientParams.add(regionFilterId);
                    }
                    clientSql.append("ORDER BY r.regionName, c.name");
                    try (PreparedStatement ps = conn.prepareStatement(clientSql.toString())) {
                        for (int i = 0; i < clientParams.size(); i++) {
                            ps.setObject(i + 1, clientParams.get(i));
                        }
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                int regionId = rs.getInt("regionID");
                                RegionRow row = regionData.get(regionId);
                                if (row == null && (regionFilterId == null || regionFilterId.equals(regionId))) {
                                    row = new RegionRow();
                                    row.regionId = regionId;
                                    row.regionName = rs.getString("regionName");
                                    regionData.put(regionId, row);
                                }
                                if (row != null) {
                                    String name = rs.getString("name");
                                    if (name != null && !name.trim().isEmpty()) {
                                        row.clients.add(name.trim());
                                    }
                                }
                            }
                        }
                    }

                    StringBuilder farmerSql = new StringBuilder();
                    farmerSql.append("SELECT ci.regionID, r.regionName, f.name ")
                             .append("FROM Farmers f ")
                             .append("INNER JOIN City ci ON f.cityID = ci.cityID ")
                             .append("INNER JOIN region r ON ci.regionID = r.regionID ");
                    List<Object> farmerParams = new ArrayList<>();
                    if (regionFilterId != null) {
                        farmerSql.append("WHERE ci.regionID = ? ");
                        farmerParams.add(regionFilterId);
                    }
                    farmerSql.append("ORDER BY r.regionName, f.name");
                    try (PreparedStatement ps = conn.prepareStatement(farmerSql.toString())) {
                        for (int i = 0; i < farmerParams.size(); i++) {
                            ps.setObject(i + 1, farmerParams.get(i));
                        }
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                int regionId = rs.getInt("regionID");
                                RegionRow row = regionData.get(regionId);
                                if (row == null && (regionFilterId == null || regionFilterId.equals(regionId))) {
                                    row = new RegionRow();
                                    row.regionId = regionId;
                                    row.regionName = rs.getString("regionName");
                                    regionData.put(regionId, row);
                                }
                                if (row != null) {
                                    String name = rs.getString("name");
                                    if (name != null && !name.trim().isEmpty()) {
                                        row.farmers.add(name.trim());
                                    }
                                }
                            }
                        }
                    }

                    StringBuilder storageSql = new StringBuilder();
                    storageSql.append("SELECT ci.regionID, r.regionName, s.companyName AS storageName ")
                              .append("FROM storage s ")
                              .append("INNER JOIN City ci ON s.cityID = ci.cityID ")
                              .append("INNER JOIN region r ON ci.regionID = r.regionID ");
                    List<Object> storageParams = new ArrayList<>();
                    if (regionFilterId != null) {
                        storageSql.append("WHERE ci.regionID = ? ");
                        storageParams.add(regionFilterId);
                    }
                    storageSql.append("ORDER BY r.regionName, storageName");
                    try (PreparedStatement ps = conn.prepareStatement(storageSql.toString())) {
                        for (int i = 0; i < storageParams.size(); i++) {
                            ps.setObject(i + 1, storageParams.get(i));
                        }
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                int regionId = rs.getInt("regionID");
                                RegionRow row = regionData.get(regionId);
                                if (row == null && (regionFilterId == null || regionFilterId.equals(regionId))) {
                                    row = new RegionRow();
                                    row.regionId = regionId;
                                    row.regionName = rs.getString("regionName");
                                    regionData.put(regionId, row);
                                }
                                if (row != null) {
                                    String name = rs.getString("storageName");
                                    if (name != null && !name.trim().isEmpty()) {
                                        row.storages.add(name.trim());
                                    }
                                }
                            }
                        }
                    }

                    StringBuilder logisticsSql = new StringBuilder();
                    logisticsSql.append("SELECT ci.regionID, r.regionName, ")
                                .append("COALESCE(NULLIF(l.contactPerson, ''), CONCAT('Carrier #', l.logisticID, ' ', COALESCE(l.licenseplate, ''))) AS carrierName ")
                                .append("FROM Logistics l ")
                                .append("INNER JOIN City ci ON l.cityID = ci.cityID ")
                                .append("INNER JOIN region r ON ci.regionID = r.regionID ");
                    List<Object> logisticsParams = new ArrayList<>();
                    if (regionFilterId != null) {
                        logisticsSql.append("WHERE ci.regionID = ? ");
                        logisticsParams.add(regionFilterId);
                    }
                    logisticsSql.append("ORDER BY r.regionName, carrierName");
                    try (PreparedStatement ps = conn.prepareStatement(logisticsSql.toString())) {
                        for (int i = 0; i < logisticsParams.size(); i++) {
                            ps.setObject(i + 1, logisticsParams.get(i));
                        }
                        try (ResultSet rs = ps.executeQuery()) {
                            while (rs.next()) {
                                int regionId = rs.getInt("regionID");
                                RegionRow row = regionData.get(regionId);
                                if (row == null && (regionFilterId == null || regionFilterId.equals(regionId))) {
                                    row = new RegionRow();
                                    row.regionId = regionId;
                                    row.regionName = rs.getString("regionName");
                                    regionData.put(regionId, row);
                                }
                                if (row != null) {
                                    String name = rs.getString("carrierName");
                                    if (name != null && !name.trim().isEmpty()) {
                                        row.logistics.add(name.trim());
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    List<RegionRow> rows = new ArrayList<>(regionData.values());
    int totalRegions = rows.size();
    int totalClients = 0;
    int totalFarmers = 0;
    int totalStorages = 0;
    int totalLogistics = 0;
    for (RegionRow row : rows) {
        totalClients += row.clients.size();
        totalFarmers += row.farmers.size();
        totalStorages += row.storages.size();
        totalLogistics += row.logistics.size();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Regional Demographics Report</title>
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
            width: min(1150px, 100%);
            background: var(--surface);
            border-radius: 20px;
            padding: 2.25rem;
            box-shadow: 0 25px 60px rgba(15, 23, 42, 0.1);
            border: 1px solid var(--border);
        }

        h1 { margin: 0; font-size: 1.9rem; letter-spacing: -0.02em; }
        p.muted { color: var(--muted); margin: 0.4rem 0 1.2rem; }

        form.filters {
            display:flex;
            gap:0.75rem;
            flex-wrap:wrap;
            margin-bottom:1rem;
        }
        form.filters label {
            display:flex;
            flex-direction:column;
            gap:4px;
            font-weight:600;
        }
        form.filters select {
            padding:0.55rem 0.6rem;
            border-radius:10px;
            border:1px solid var(--border);
            min-width:210px;
        }
        form.filters button, form.filters a {
            padding:0.55rem 1rem;
            border-radius:10px;
            border:none;
            background:var(--accent);
            color:#fff;
            font-weight:700;
            cursor:pointer;
            text-decoration:none;
        }
        form.filters a.clear {
            background:#fff;
            border:1px solid var(--border);
            color:var(--text);
        }

        .stat-grid {
            display:grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap:0.85rem;
            margin: 1rem 0;
        }
        .stat-card {
            border:1px solid var(--border);
            border-radius:14px;
            padding:0.9rem 1rem;
            background:rgba(0,0,0,0.02);
        }
        .stat-card span.label {
            font-size:0.8rem;
            text-transform:uppercase;
            letter-spacing:0.08em;
            color:var(--muted);
        }
        .stat-card strong {
            display:block;
            font-size:1.75rem;
            margin-top:0.35rem;
        }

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
            font-size: 0.95rem;
            border-bottom: 1px solid var(--border);
            vertical-align: top;
        }
        th { background: rgba(0,0,0,0.03); font-weight: 700; }
        tbody tr:nth-child(odd) td { background: rgba(0,0,0,0.02); }
        .muted { color: var(--muted); }
        a.back { color: var(--accent); text-decoration: none; font-weight: 600; }
        .list {
            display:flex;
            flex-wrap:wrap;
            gap:0.35rem;
            margin-top:0.4rem;
        }
        .pill {
            display:inline-flex;
            align-items:center;
            border-radius:999px;
            background:rgba(37,99,235,0.12);
            padding:0.15rem 0.6rem;
            font-size:0.82rem;
            font-weight:600;
            color:#1d4ed8;
        }
        .names span {
            background:rgba(15,23,42,0.04);
            padding:0.2rem 0.45rem;
            border-radius:8px;
            font-size:0.83rem;
        }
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

            <h1 style="margin:0;">Regional Demographics Report</h1>
        </div>

        <p class="muted">See which clients, storage partners, farmers, and carriers operate per region.</p>

        <form class="filters" method="get" action="demographicsReport.jsp">
            <label>
                Region
                <select name="regionID">
                    <option value="">All regions</option>
                    <% for (OptionItem r : regions) { %>
                        <option value="<%= r.id %>" <%= (regionFilterId != null && regionFilterId.equals(r.id)) ? "selected" : "" %>><%= esc(r.name) %></option>
                    <% } %>
                </select>
            </label>
            <div style="display:flex; gap:0.6rem; align-items:flex-end;">
                <button type="submit">Apply</button>
                <a class="clear" href="demographicsReport.jsp">Clear</a>
            </div>
        </form>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } else { %>
            <div class="stat-grid">
                <div class="stat-card">
                    <span class="label">Regions in view</span>
                    <strong><%= totalRegions %></strong>
                    <span class="muted"><%= regionFilterId != null ? "Filtered selection" : "Across entire network" %></span>
                </div>
                <div class="stat-card">
                    <span class="label">Clients</span>
                    <strong><%= totalClients %></strong>
                    <span class="muted">Active listings</span>
                </div>
                <div class="stat-card">
                    <span class="label">Farmers</span>
                    <strong><%= totalFarmers %></strong>
                    <span class="muted">Registered growers</span>
                </div>
                <div class="stat-card">
                    <span class="label">Storage</span>
                    <strong><%= totalStorages %></strong>
                    <span class="muted">Warehouses &amp; depots</span>
                </div>
                <div class="stat-card">
                    <span class="label">Logistics</span>
                    <strong><%= totalLogistics %></strong>
                    <span class="muted">Carriers</span>
                </div>
            </div>

            <h2>Regional breakdown</h2>
            <% if (rows.isEmpty()) { %>
                <p class="muted">No regions available for this view.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Region</th>
                            <th>Clients</th>
                            <th>Farmers</th>
                            <th>Storage</th>
                            <th>Logistics</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (RegionRow row : rows) { %>
                            <tr>
                                <td><strong><%= esc(row.regionName != null ? row.regionName : "Unassigned") %></strong></td>
                                <td>
                                    <span class="pill"><%= row.clients.size() %> total</span>
                                    <% if (row.clients.isEmpty()) { %>
                                        <div class="muted" style="margin-top:0.35rem;">None listed</div>
                                    <% } else { %>
                                        <div class="list names">
                                            <% for (int i = 0; i < row.clients.size(); i++) { %>
                                                <span><%= esc(row.clients.get(i)) %></span>
                                            <% } %>
                                        </div>
                                    <% } %>
                                </td>
                                <td>
                                    <span class="pill"><%= row.farmers.size() %> total</span>
                                    <% if (row.farmers.isEmpty()) { %>
                                        <div class="muted" style="margin-top:0.35rem;">None listed</div>
                                    <% } else { %>
                                        <div class="list names">
                                            <% for (int i = 0; i < row.farmers.size(); i++) { %>
                                                <span><%= esc(row.farmers.get(i)) %></span>
                                            <% } %>
                                        </div>
                                    <% } %>
                                </td>
                                <td>
                                    <span class="pill"><%= row.storages.size() %> total</span>
                                    <% if (row.storages.isEmpty()) { %>
                                        <div class="muted" style="margin-top:0.35rem;">None listed</div>
                                    <% } else { %>
                                        <div class="list names">
                                            <% for (int i = 0; i < row.storages.size(); i++) { %>
                                                <span><%= esc(row.storages.get(i)) %></span>
                                            <% } %>
                                        </div>
                                    <% } %>
                                </td>
                                <td>
                                    <span class="pill"><%= row.logistics.size() %> total</span>
                                    <% if (row.logistics.isEmpty()) { %>
                                        <div class="muted" style="margin-top:0.35rem;">None listed</div>
                                    <% } else { %>
                                        <div class="list names">
                                            <% for (int i = 0; i < row.logistics.size(); i++) { %>
                                                <span><%= esc(row.logistics.get(i)) %></span>
                                            <% } %>
                                        </div>
                                    <% } %>
                                </td>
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
