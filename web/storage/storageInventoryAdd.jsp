<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.net.URLEncoder" %>
<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }
%>
<%
    String storageIdParam = request.getParameter("storageID");
    Integer storageId = null;
    if (storageIdParam != null && !storageIdParam.trim().isEmpty()) {
        try { storageId = Integer.parseInt(storageIdParam.trim()); } catch (NumberFormatException ignore) {}
    }

    String message = null;
    String error = null;

    // Option lists
    List<String[]> crops = new ArrayList<>();   // [id, name]
    List<String[]> grades = new ArrayList<>();  // [id, name]
    Map<Integer, String> farmers = new LinkedHashMap<>();

    // Handle add
    if ("add".equals(request.getParameter("action"))) {
        try {
            if (storageId == null) {
                throw new IllegalArgumentException("Storage ID is required to add inventory.");
            }
            int cropId = Integer.parseInt(request.getParameter("cropID"));
            String gradeParam = request.getParameter("gradeID");
            Integer gradeId = (gradeParam != null && !gradeParam.trim().isEmpty()) ? Integer.parseInt(gradeParam.trim()) : null;
            int farmerId = Integer.parseInt(request.getParameter("farmerID"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            int price = Integer.parseInt(request.getParameter("price"));

            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "INSERT INTO cropinventory (storageID, cropID, cropGrade, farmerID, stockQuantity, price, depositedDate) "
                       + "VALUES (?, ?, ?, ?, ?, ?, NOW())";
            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, storageId);
                ps.setInt(2, cropId);
                if (gradeId != null) ps.setInt(3, gradeId); else ps.setNull(3, Types.INTEGER);
                ps.setInt(4, farmerId);
                ps.setInt(5, quantity);
                ps.setInt(6, price);
                int rows = ps.executeUpdate();
                if (rows > 0) {
                    String msg = URLEncoder.encode("Inventory added successfully.", "UTF-8");
                    response.sendRedirect("storageWarehouse.jsp?storageID=" + storageId + "&showInventory=1&message=" + msg);
                    return;
                } else {
                    error = "No rows inserted.";
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Warehouse Inventory</title>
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
        @media (min-width: 640px) {
            .compact-row { grid-template-columns: repeat(2, minmax(0,1fr)); }
        }
        .actions { display:flex; gap:0.85rem; flex-wrap:wrap; margin-top:1.1rem; }
        button, a.button { padding:0.75rem 1.2rem; border:none; border-radius:12px; background:var(--accent); color:#fff; font-weight:700; cursor:pointer; text-decoration:none; }
        a.button.secondary, button.secondary { background:#e2e8f0; color:#0f172a; }
        a.button.outline, button.outline { background:#fff; color:var(--text); border:1px solid var(--border); }
        .alert { padding:0.75rem 1rem; border-radius:10px; margin-bottom:0.8rem; }
        .alert.error { background:#fef2f2; color:#b91c1c; border:1px solid #fecaca; }
    </style>
</head>
<body>
    <main>
        <h1>Add Warehouse Inventory</h1>
        <p>Add crop inventory for farmers.<% if (storageId != null) { %> Storage ID: <strong><%= storageId %></strong><% } %></p>

        <% if (error != null) { %>
            <div class="alert error"><%= esc(error) %></div>
        <% } %>

        <form method="post" action="storageInventoryAdd.jsp">
            <input type="hidden" name="action" value="add">
            <% if (storageId != null) { %>
                <input type="hidden" name="storageID" value="<%= storageId %>">
            <% } %>

            <div>
                <label for="cropID">Crop</label>
                <select id="cropID" name="cropID" required>
                    <% for (String[] c : crops) { %>
                        <option value="<%= c[0] %>"><%= esc(c[1]) %> (#<%= c[0] %>)</option>
                    <% } %>
                </select>
            </div>

            <div>
                <label for="gradeID">Grade (optional)</label>
                <select id="gradeID" name="gradeID">
                    <option value="">-- None --</option>
                    <% for (String[] g : grades) { %>
                        <option value="<%= g[0] %>"><%= esc(g[1]) %> (#<%= g[0] %>)</option>
                    <% } %>
                </select>
            </div>

            <div>
                <label for="farmerID">Farmer</label>
                <select id="farmerID" name="farmerID" required>
                    <% for (Map.Entry<Integer,String> f : farmers.entrySet()) { %>
                        <option value="<%= f.getKey() %>"><%= esc(f.getValue()) %> (#<%= f.getKey() %>)</option>
                    <% } %>
                </select>
            </div>

            <div class="compact-row">
                <div>
                    <label for="quantity">Quantity in kg</label>
                    <input type="number" id="quantity" name="quantity" min="1" required style="max-width:240px;">
                </div>
                <div>
                    <label for="price">Price (PHP)</label>
                    <input type="number" id="price" name="price" min="1" required style="max-width:240px;">
                </div>
            </div>

            <div class="actions">
                <button type="submit">Add inventory</button>
                <% if (storageId != null) { %>
                    <a class="button secondary" href="storageWarehouse.jsp?storageID=<%= storageId %>&showInventory=1">Back to inventory</a>
                <% } else { %>
                    <a class="button secondary" href="storageWarehouse.jsp">Back to inventory</a>
                <% } %>
            </div>
        </form>
    </main>
</body>
</html>
