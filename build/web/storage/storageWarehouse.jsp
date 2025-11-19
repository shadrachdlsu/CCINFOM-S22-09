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

    private static class ActiveOrder {
        long orderId;
        java.sql.Date orderDate;
        String statusName;
        Integer logisticId;
        String license;
        String contactPerson;
        String contactNumber;
        List<ActiveItem> items = new ArrayList<>();
    }

    private static class ActiveItem {
        Integer cropId;
        int quantity;
    }
%>
<%
    String storageIdParam = request.getParameter("storageID");
    Integer storageId = null;
    if (storageIdParam != null && !storageIdParam.trim().isEmpty()) {
        try { storageId = Integer.parseInt(storageIdParam.trim()); } catch (NumberFormatException ignore) {}
    }
    String inventorySearch = request.getParameter("inventorySearch");
    String showInventoryParam = request.getParameter("showInventory");
    boolean showInventory = "1".equals(showInventoryParam);
    // If they came from the login with a storageID, automatically display inventory.
    if (showInventoryParam == null && storageId != null) {
        showInventory = true;
    }

    String message = request.getParameter("message");
    String error = null;
    String storageName = null;

    if (storageId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement("SELECT companyName, status FROM storage WHERE storageID = ?")) {
                ps.setInt(1, storageId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int status = rs.getInt("status");
                        storageName = rs.getString("companyName");
                        if (status != 1) {
                            error = "Storage #" + storageId + " is inactive. Please contact an administrator.";
                            storageId = null;
                            showInventory = false;
                        }
                    } else {
                        error = "Storage ID #" + storageId + " was not found.";
                        storageId = null;
                        showInventory = false;
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
            storageId = null;
            showInventory = false;
        }
    }

    // Option lists
    List<String[]> crops = new ArrayList<>();   // [id, name]
    List<String[]> grades = new ArrayList<>();  // [id, name]
    Map<Integer, String> farmers = new LinkedHashMap<>();
    List<Map<String, Object>> inventoryRows = new ArrayList<>();
    List<ActiveOrder> activeOrders = new ArrayList<>();
    Map<Long, ActiveOrder> activeOrderLookup = new LinkedHashMap<>();

    // Load dropdown data
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword")) {

            try (PreparedStatement ps = conn.prepareStatement("SELECT cropID, cropName FROM crops ORDER BY cropName");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    crops.add(new String[] { String.valueOf(rs.getInt("cropID")), rs.getString("cropName") });
                }
            }

            try (PreparedStatement ps = conn.prepareStatement("SELECT gradeID, gradeName FROM cropgrades ORDER BY gradeName");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    grades.add(new String[] { String.valueOf(rs.getInt("gradeID")), rs.getString("gradeName") });
                }
            }

            try (PreparedStatement ps = conn.prepareStatement("SELECT farmerID, name FROM Farmers ORDER BY name");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    farmers.put(rs.getInt("farmerID"), rs.getString("name"));
                }
            }
        }
    } catch (Exception ex) {
        error = ex.getMessage();
    }

    // Load existing inventory (optional)
    if (error == null && storageId != null && showInventory) {
        String search = inventorySearch != null ? inventorySearch.trim().toLowerCase() : "";
        StringBuilder sql = new StringBuilder(
            "SELECT ci.inventoryID, ci.stockQuantity, ci.price, ci.depositedDate, "
          + "c.cropName, g.gradeName, f.name AS farmerName "
          + "FROM cropinventory ci "
          + "LEFT JOIN crops c ON ci.cropID = c.cropID "
          + "LEFT JOIN cropgrades g ON ci.cropGrade = g.gradeID "
          + "LEFT JOIN Farmers f ON ci.farmerID = f.farmerID "
          + "WHERE ci.storageID = ?"
        );
        boolean hasSearch = !search.isEmpty();
        if (hasSearch) {
            sql.append(" AND (LOWER(c.cropName) LIKE ? OR LOWER(g.gradeName) LIKE ? OR LOWER(f.name) LIKE ?)");
        }
        sql.append(" ORDER BY ci.depositedDate DESC, ci.inventoryID DESC");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                int idx = 1;
                ps.setInt(idx++, storageId);
                if (hasSearch) {
                    String like = "%" + search + "%";
                    ps.setString(idx++, like);
                    ps.setString(idx++, like);
                    ps.setString(idx++, like);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> row = new HashMap<>();
                        row.put("id", rs.getInt("inventoryID"));
                        row.put("crop", rs.getString("cropName"));
                        row.put("grade", rs.getString("gradeName"));
                        row.put("farmer", rs.getString("farmerName"));
                        row.put("qty", rs.getInt("stockQuantity"));
                        row.put("price", rs.getInt("price"));
                        row.put("date", rs.getTimestamp("depositedDate"));
                        inventoryRows.add(row);
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    // Load active orders heading to this warehouse (requires linked logistic and not completed)
    if (error == null && storageId != null) {
        String activeSql =
            "SELECT DISTINCT o.orderID, o.orderDate, o.statusID, os.orderStatusName, "
          + "l.logisticID, l.licenseplate, l.contactPerson, l.contactNumber "
          + "FROM orders o "
          + "JOIN orderdetails od ON od.orderID = o.orderID "
          + "JOIN cropinventory ci ON ci.cropID = od.cropID AND ci.farmerID = od.farmerID AND ci.storageID = ? "
          + "LEFT JOIN orderstatus os ON os.orderStatusID = o.statusID "
          + "LEFT JOIN Logistics l ON l.logisticID = o.logisticID "
          + "WHERE o.logisticID IS NOT NULL "
          + "AND (LOWER(os.orderStatusName) LIKE '%transit%' "
          + "     OR LOWER(os.orderStatusName) LIKE '%route%' "
          + "     OR LOWER(os.orderStatusName) LIKE '%driver%') "
          + "ORDER BY o.orderDate DESC, o.orderID DESC";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(activeSql)) {
                ps.setInt(1, storageId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ActiveOrder ao = new ActiveOrder();
                        ao.orderId = rs.getLong("orderID");
                        ao.orderDate = rs.getDate("orderDate");
                        ao.statusName = rs.getString("orderStatusName");
                        ao.logisticId = rs.getObject("logisticID") != null ? rs.getInt("logisticID") : null;
                        ao.license = rs.getString("licenseplate");
                        ao.contactPerson = rs.getString("contactPerson");
                        ao.contactNumber = rs.getString("contactNumber");
                        activeOrders.add(ao);
                        activeOrderLookup.put(ao.orderId, ao);
                    }
                }
            }
        } catch (Exception ex) {
            // Do not override inventory error if already set
            if (error == null) {
                error = ex.getMessage();
            }
        }
    }

    // Fetch products per active order for this warehouse
    if (error == null && !activeOrders.isEmpty()) {
        StringBuilder place = new StringBuilder();
        for (int i = 0; i < activeOrders.size(); i++) {
            if (i > 0) place.append(",");
            place.append("?");
        }
        String itemSql =
            "SELECT od.orderID, od.cropID, od.orderQuantity "
          + "FROM orderdetails od "
          + "JOIN cropinventory ci ON ci.cropID = od.cropID AND ci.farmerID = od.farmerID AND ci.storageID = ? "
          + "WHERE od.orderID IN (" + place + ")";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(itemSql)) {
                int idx = 1;
                ps.setInt(idx++, storageId);
                for (ActiveOrder ao : activeOrders) {
                    ps.setLong(idx++, ao.orderId);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        long oid = rs.getLong("orderID");
                        ActiveOrder ao = activeOrderLookup.get(oid);
                        if (ao != null) {
                            ActiveItem it = new ActiveItem();
                            it.cropId = rs.getInt("cropID");
                            it.quantity = rs.getInt("orderQuantity");
                            ao.items.add(it);
                        }
                    }
                }
            }
        } catch (Exception ex) {
            // Ignore item load errors to preserve main page
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Warehouse - Storage</title>
    <style>
        :root {
            font-family: "Segoe UI", system-ui, -apple-system, sans-serif;
            --bg: #f3f4f8;
            --card: #fff;
            --text: #0f172a;
            --muted: #6b7280;
            --border: rgba(15,23,42,0.1);
            --accent: #2563eb;
        }
        body { margin:0; min-height:100vh; display:flex; align-items:center; justify-content:center; background:var(--bg); padding:2rem; color:var(--text);}
        main { width:min(720px,100%); background:var(--card); border-radius:18px; padding:2.4rem 2.2rem; box-shadow:0 24px 50px rgba(15,23,42,0.12); border:1px solid var(--border); }
        h1 { margin:0 0 0.35rem 0; }
        p { margin:0 0 1.2rem 0; color:var(--muted); }
        form { display:grid; gap:1.1rem; }
        label { font-weight:700; color:var(--text); margin-bottom:0.25rem; display:block; }
        select,input { width:100%; padding:0.7rem 0.75rem; border-radius:12px; border:1px solid var(--border); }
        .compact-row { display:grid; grid-template-columns: 1fr; gap:0.9rem; align-items:flex-start; }
        .actions { display:flex; gap:0.85rem; flex-wrap:wrap; margin-top:1.1rem; }
        button, a.button { padding:0.75rem 1.2rem; border:none; border-radius:12px; background:var(--accent); color:#fff; font-weight:700; cursor:pointer; text-decoration:none; }
        a.button.secondary, button.secondary { background:#e2e8f0; color:#0f172a; }
        a.button.outline, button.outline { background:#fff; color:var(--text); border:1px solid var(--border); }
        .alert { padding:0.75rem 1rem; border-radius:10px; margin-bottom:0.8rem; }
        .alert.success { background:#ecfdf3; color:#166534; border:1px solid #bbf7d0; }
        .alert.error { background:#fef2f2; color:#b91c1c; border:1px solid #fecaca; }
        .section { margin-top:2rem; }
        .section header { display:flex; justify-content:space-between; align-items:center; margin-bottom:0.6rem; gap:1rem; flex-wrap:wrap; }
        table { width:100%; border-collapse:collapse; }
        th, td { padding:0.75rem 0.6rem; border-bottom:1px solid var(--border); text-align:left; }
        th { background:#f8fafc; font-weight:700; }
        .muted { color:var(--muted); }
        form.inventory-controls { display:flex; gap:0.6rem; flex-wrap:wrap; align-items:center; }
        form.inventory-controls input[type="search"] { min-width:200px; }
        .pill { display:inline-block; padding:0.2rem 0.55rem; background:#eef2ff; color:#312e81; border-radius:999px; font-size:12px; font-weight:700; }
        @media print {
            body * { visibility: hidden; }
            .inventory-table, .inventory-table * { visibility: visible; }
            .inventory-table { position: absolute; left: 0; top: 0; width: 100%; }
        }
        .sub-card { margin-top:1.2rem; border:1px solid var(--border); border-radius:12px; padding:1rem; background:#f8fafc; }
        .sub-card h3 { margin:0 0 0.4rem 0; }
    </style>
</head>
<body>
    <main>
        <h1>Storage Warehouse</h1>
        <p>
            Add crop inventory for farmers.
            <% if (storageId != null && storageName != null) { %>
                Storage #<strong><%= storageId %></strong> &middot; <%= esc(storageName) %>
            <% } else if (storageId != null) { %>
                Storage ID: <strong><%= storageId %></strong>
            <% } %>
        </p>

        <% if (message != null) { %>
            <div class="alert success"><%= esc(message) %></div>
        <% } %>
        <% if (error != null) { %>
            <div class="alert error"><%= esc(error) %></div>
        <% } %>

        <section class="section" id="inventory">
            <header>
                <div>
                    <h2 style="margin:0;">Current Inventory</h2>
                    <p class="muted" style="margin:0.25rem 0 0 0;">Search and print items stored in this warehouse.</p>
                </div>
                <% if (storageId != null) { %>
                    <form class="inventory-controls" method="get" action="storageWarehouse.jsp">
                        <input type="hidden" name="showInventory" value="1">
                        <input type="hidden" name="storageID" value="<%= storageId %>">
                        <input type="search" name="inventorySearch" placeholder="Search crop, grade, farmer" value="<%= esc(inventorySearch) %>">
                        <a class="button secondary" href="storageWarehouse.jsp?storageID=<%= storageId %>&showInventory=1">Reset</a>
                        <button type="button" class="outline" onclick="window.print()">Print</button>
                        <a class="button outline" href="storageInventoryAdd.jsp?storageID=<%= storageId %>">Add inventory</a>
                    </form>
                <% } %>
            </header>

            <% if (storageId == null) { %>
                <p class="muted">Enter a Storage ID above to load inventory.</p>
            <% } else if (!showInventory) { %>
                <p class="muted">Inventory will load automatically for this storage.</p>
            <% } else if (inventoryRows.isEmpty()) { %>
                <p class="muted">No inventory found for this storage<% if (inventorySearch != null && !inventorySearch.trim().isEmpty()) { %> matching "<%= esc(inventorySearch) %>"<% } %>.</p>
            <% } else { %>
                <table class="inventory-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Crop</th>
                            <th>Grade</th>
                            <th>Farmer</th>
                            <th>Qty (kg)</th>
                            <th>Price (PHP)</th>
                            <th>Deposited</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, Object> row : inventoryRows) { %>
                            <tr>
                                <td>#<%= row.get("id") %></td>
                                <td><%= esc((String)row.get("crop")) %></td>
                                <td><%= row.get("grade") != null ? esc((String)row.get("grade")) : "<span class='pill'>No grade</span>" %></td>
                                <td><%= row.get("farmer") != null ? esc((String)row.get("farmer")) : "Unknown" %></td>
                                <td><%= row.get("qty") %></td>
                                <td><%= row.get("price") %></td>
                                <td><%= row.get("date") != null ? row.get("date").toString() : "N/A" %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </section>

        <section class="section" id="active-orders">
            <div class="sub-card">
                <h3 style="margin:0 0 0.35rem 0;">Active logistics heading here</h3>
                <p class="muted" style="margin:0 0 0.8rem 0;">Orders tied to this warehouse with riders en route (not completed/delivered/cancelled).</p>
                <% if (storageId == null) { %>
                    <p class="muted">Enter a Storage ID to view related orders.</p>
                <% } else if (activeOrders.isEmpty()) { %>
                    <p class="muted">No active orders currently assigned to riders for this warehouse.</p>
                <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>Order</th>
                                <th>Date</th>
                                <th>Status</th>
                                <th>Products</th>
                                <th>Rider / Plate</th>
                                <th>Contact</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (ActiveOrder ao : activeOrders) { %>
                            <tr>
                                <td>#<%= ao.orderId %></td>
                                <td><%= ao.orderDate != null ? ao.orderDate.toString() : "N/A" %></td>
                                <td><%= esc(ao.statusName != null ? ao.statusName : "Unknown") %></td>
                                <td>
                                    <% if (ao.items.isEmpty()) { %>
                                        <span class="muted">No line items found</span>
                                    <% } else { %>
                                        <ul style="margin:0; padding-left:1.2rem;">
                                            <% for (ActiveItem it : ao.items) { %>
                                                <li>Crop #<%= it.cropId %> - <%= it.quantity %> kg</li>
                                            <% } %>
                                        </ul>
                                    <% } %>
                                </td>
                                <td>
                                    <% if (ao.logisticId != null) { %>
                                        Rider #<%= ao.logisticId %><% if (ao.license != null) { %> (<%= esc(ao.license) %>)<% } %>
                                    <% } else { %>
                                        Not assigned
                                    <% } %>
                                </td>
                                <td>
                                    <% if (ao.contactPerson != null) { %>
                                        <%= esc(ao.contactPerson) %><% if (ao.contactNumber != null && !ao.contactNumber.trim().isEmpty()) { %> - <%= esc(ao.contactNumber) %><% } %>
                                    <% } else { %>
                                        N/A
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </section>

    </main>
</body>
</html>
