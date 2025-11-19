<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="storage.updateStorage" %>
<%@ page import="java.sql.*" %>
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

    private Integer parseIntOrNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        try {
            return Integer.parseInt(trimmed);
        } catch (NumberFormatException ex) {
            return null;
        }
    }
%>
<%
    String message = "";
    String action = request.getParameter("action");
    String storageIdParam = request.getParameter("storageID");

    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedStatus   = request.getParameter("status");

    if (selectedStatus == null || selectedStatus.trim().isEmpty()) {
        selectedStatus = "1";
    }

    updateStorage storageRecord = null;
    boolean showEditor = false;

    if ("load".equals(action)) {
        Integer id = parseIntOrNull(storageIdParam);
        if (id == null) {
            message = "Please enter a valid numeric Storage ID.";
        } else {
            try {
                storageRecord = new updateStorage();
                if (storageRecord.load(id)) {
                    showEditor = true;
                    selectedRegionID = String.valueOf(storageRecord.regionID);
                    selectedCityID = String.valueOf(storageRecord.cityID);
                    selectedStatus = String.valueOf(storageRecord.status);
                    message = "Storage loaded.";
                } else {
                    message = "Storage record not found.";
                }
            } catch (Exception e) {
                message = "Error loading storage: " + e.getMessage();
            }
        }
    } else if ("refresh".equals(action) || "update".equals(action)) {
        Integer id = parseIntOrNull(storageIdParam);
        if (id == null) {
            message = "Storage ID missing. Load a record first.";
        } else {
            storageRecord = new updateStorage();
            storageRecord.storageID = id;
            storageRecord.cityID = parseIntOrNull(selectedCityID) != null ? parseIntOrNull(selectedCityID) : 0;
            storageRecord.companyName = request.getParameter("companyName");
            storageRecord.contactPerson = request.getParameter("contactPerson");
            storageRecord.contactNumber = request.getParameter("contactNumber");
            storageRecord.email = request.getParameter("email");
            storageRecord.address = request.getParameter("address");
            Integer parsedStatus = parseIntOrNull(selectedStatus);
            storageRecord.status = parsedStatus != null ? parsedStatus : 1;

            showEditor = true;

            if ("update".equals(action)) {
                try {
                    int result = storageRecord.update();
                    if (result > 0) {
                        message = "Storage updated successfully.";
                        if (storageRecord.load(id)) {
                            selectedRegionID = String.valueOf(storageRecord.regionID);
                            selectedCityID = String.valueOf(storageRecord.cityID);
                            selectedStatus = String.valueOf(storageRecord.status);
                        }
                    } else {
                        message = "No changes were saved. Please verify your input.";
                    }
                } catch (Exception e) {
                    message = "Error updating storage: " + e.getMessage();
                }
            }
        }
    }

    if (storageRecord == null && showEditor) {
        showEditor = false;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Update Storage</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        :root {
            --background:#f5f7fb;
            --card:#fff;
            --text:#0f172a;
            --muted:#6b7280;
            --accent:#2563eb;
            --border:#e5e7eb;
            --radius:12px;
        }
        body {
            margin:0;
            min-height:100vh;
            background:var(--background);
            font-family:"Segoe UI",system-ui,sans-serif;
            color:var(--text);
            display:flex;
            justify-content:center;
            padding:2.5rem 1rem;
        }
        .card {
            width:min(980px,100%);
            background:var(--card);
            border-radius:24px;
            padding:2.5rem;
            border:1px solid var(--border);
            box-shadow:0 24px 60px rgba(15,23,42,0.12);
        }
        .header {
            display:flex;
            gap:1rem;
            align-items:center;
            margin-bottom:1.5rem;
        }
        .back {
            width:46px;
            height:46px;
            border-radius:12px;
            background:var(--accent);
            color:#fff;
            display:inline-flex;
            align-items:center;
            justify-content:center;
            font-size:1.5rem;
            text-decoration:none;
            font-weight:700;
        }
        h1 { margin:0; }
        .message {
            padding:0.9rem 1rem;
            border-radius:var(--radius);
            background:#dbeafe;
            border-left:4px solid var(--accent);
            margin-bottom:1rem;
        }
        .section-card {
            border:1px solid var(--border);
            border-radius:var(--radius);
            padding:1.3rem;
            margin-bottom:1.2rem;
            background:#fff;
        }
        label {
            display:block;
            font-weight:600;
            margin-top:0.9rem;
        }
        input, select, textarea {
            width:100%;
            margin-top:0.35rem;
            border-radius:var(--radius);
            border:1px solid var(--border);
            padding:0.7rem 0.9rem;
        }
        textarea { resize:vertical; }
        button {
            margin-top:1.2rem;
            border:none;
            border-radius:var(--radius);
            background:var(--accent);
            color:#fff;
            padding:0.85rem 1.5rem;
            font-weight:600;
            cursor:pointer;
        }
    </style>
</head>
<body>
<div class="card">
    <div class="header">
        <a class="back" href="storageRead.jsp">&lt;</a>
        <div>
            <h1>Update storage</h1>
            <p style="margin:0; color:var(--muted);">Locate an ID then edit its company details.</p>
        </div>
    </div>

    <% if (message != null && !message.isEmpty()) { %>
        <div class="message"><%= esc(message) %></div>
    <% } %>

    <div class="section-card">
        <h2 style="margin-top:0;">Find storage</h2>
        <form method="post" action="updateStorage.jsp">
            <label for="storageIDLookup">Storage ID</label>
            <input type="number" id="storageIDLookup" name="storageID" required value="<%= esc(storageIdParam != null ? storageIdParam : "") %>">
            <button type="submit" name="action" value="load">Load storage</button>
        </form>
    </div>

    <% if (showEditor && storageRecord != null) { %>
        <div class="section-card">
            <h2 style="margin-top:0;">Details for storage #<%= storageRecord.storageID %></h2>
            <form method="post" action="updateStorage.jsp" id="updateForm">
                <input type="hidden" name="storageID" value="<%= storageRecord.storageID %>">
                <input type="hidden" name="action" id="formAction" value="update">

                <label for="regionID">Region</label>
                <select id="regionID" name="regionID"
                        onchange="document.getElementById('formAction').value='refresh'; this.form.submit();">
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            try (Connection conn = DriverManager.getConnection(
                                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                                     "root","p@ssword");
                                 PreparedStatement ps = conn.prepareStatement(
                                     "SELECT regionID, regionName FROM Region ORDER BY regionName");
                                 ResultSet rs = ps.executeQuery()) {

                                while (rs.next()) {
                                    int rid = rs.getInt("regionID");
                                    String regionName = rs.getString("regionName");
                                    boolean sel = (selectedRegionID != null &&
                                                   selectedRegionID.equals(String.valueOf(rid)));
                    %>
                        <option value="<%= rid %>" <%= sel ? "selected" : "" %>><%= esc(regionName) %></option>
                    <%
                                }
                            }
                        } catch (Exception e) {
                    %>
                        <option disabled>Error loading regions</option>
                    <%
                        }
                    %>
                </select>

                <label for="cityID">City</label>
                <select id="cityID" name="cityID" required>
                    <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            try (Connection conn = DriverManager.getConnection(
                                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                                     "root","p@ssword")) {
                                PreparedStatement ps;
                                if (selectedRegionID != null && !selectedRegionID.isEmpty()) {
                                    ps = conn.prepareStatement(
                                        "SELECT cityID, cityName FROM City WHERE regionID = ? ORDER BY cityName");
                                    ps.setInt(1, Integer.parseInt(selectedRegionID));
                                } else {
                                    ps = conn.prepareStatement(
                                        "SELECT cityID, cityName FROM City ORDER BY cityName");
                                }

                                try (ResultSet rs = ps.executeQuery()) {
                                    while (rs.next()) {
                                        int cid = rs.getInt("cityID");
                                        String cityName = rs.getString("cityName");
                                        boolean sel = (selectedCityID != null &&
                                                       selectedCityID.equals(String.valueOf(cid)));
                    %>
                        <option value="<%= cid %>" <%= sel ? "selected" : "" %>><%= esc(cityName) %></option>
                    <%
                                    }
                                }
                                ps.close();
                            }
                        } catch (Exception e) {
                    %>
                        <option disabled>Error loading cities</option>
                    <%
                        }
                    %>
                </select>

                <label for="companyName">Company name</label>
                <input type="text" id="companyName" name="companyName" value="<%= esc(storageRecord.companyName) %>" required>

                <label for="contactPerson">Contact person</label>
                <input type="text" id="contactPerson" name="contactPerson" value="<%= esc(storageRecord.contactPerson) %>" required>

                <label for="contactNumber">Contact number</label>
                <input type="text" id="contactNumber" name="contactNumber" value="<%= esc(storageRecord.contactNumber) %>" required>

                <label for="email">Email</label>
                <input type="email" id="email" name="email" value="<%= esc(storageRecord.email) %>" required>

                <label for="address">Address</label>
                <textarea id="address" name="address" rows="3" required><%= esc(storageRecord.address) %></textarea>

                <label for="status">Status</label>
                <select id="status" name="status">
                    <option value="1" <%= "1".equals(selectedStatus) ? "selected" : "" %>>Active</option>
                    <option value="0" <%= "0".equals(selectedStatus) ? "selected" : "" %>>Inactive</option>
                </select>

                <button type="submit">Save changes</button>
            </form>
        </div>
    <% } %>
</div>
</body>
</html>
