<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.updateFarmer" %>
<%@ page import="java.sql.*" %>

<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }

    private Integer parseIntOrNull(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        if (trimmed.isEmpty()) return null;

        try { return Integer.parseInt(trimmed); }
        catch (NumberFormatException ex) { return null; }
    }
%>

<%
    String message = "";
    String action = request.getParameter("action");
    String farmerIdParam = request.getParameter("farmerID");

    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedStatus   = request.getParameter("status");

    if (selectedStatus == null || selectedStatus.trim().isEmpty()) {
        selectedStatus = "1";
    }

    updateFarmer farmerRecord = null;
    boolean showEditor = false;

    if ("load".equals(action)) {
        Integer id = parseIntOrNull(farmerIdParam);

        if (id == null) {
            message = "Please enter a valid numeric Farmer ID.";
        } else {
            try {
                farmerRecord = new updateFarmer();
                if (farmerRecord.load(id)) {
                    showEditor = true;
                    selectedRegionID = String.valueOf(farmerRecord.regionID);
                    selectedCityID   = String.valueOf(farmerRecord.cityID);
                    selectedStatus   = String.valueOf(farmerRecord.status);
                    message = "Farmer loaded.";
                } else {
                    message = "Farmer not found.";
                }
            } catch (Exception e) {
                message = "Error loading farmer: " + e.getMessage();
            }
        }
    }
    else if ("refresh".equals(action) || "update".equals(action)) {
        Integer id = parseIntOrNull(farmerIdParam);

        if (id == null) {
            message = "Farmer ID missing. Load a farmer first.";
        } else {
            farmerRecord = new updateFarmer();
            farmerRecord.farmerID       = id;
            farmerRecord.regionID       = parseIntOrNull(selectedRegionID) != null ? parseIntOrNull(selectedRegionID) : 0;
            farmerRecord.cityID         = parseIntOrNull(selectedCityID)   != null ? parseIntOrNull(selectedCityID)   : 0;
            farmerRecord.name           = request.getParameter("name");
            farmerRecord.contactNumber  = request.getParameter("contactNumber");
            farmerRecord.email          = request.getParameter("email");
            farmerRecord.address        = request.getParameter("address");

            Integer st = parseIntOrNull(selectedStatus);
            farmerRecord.status = st != null ? st : 1;

            showEditor = true;

            if ("update".equals(action)) {
                try {
                    int result = farmerRecord.update();

                    if (result > 0) {
                        message = "Farmer updated successfully.";
                        if (farmerRecord.load(id)) {
                            selectedRegionID = String.valueOf(farmerRecord.regionID);
                            selectedCityID   = String.valueOf(farmerRecord.cityID);
                            selectedStatus   = String.valueOf(farmerRecord.status);
                        }
                    } else {
                        message = "No changes were saved. Please verify your input.";
                    }
                } catch (Exception e) {
                    message = "Error updating farmer: " + e.getMessage();
                }
            }
        }
    }

    if (farmerRecord == null && showEditor) {
        showEditor = false;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Farmer</title>

    <style>
        :root {
            --bg: #f5f7fa;
            --card: #ffffff;
            --accent: #2563eb;
            --accent-hover: #1d4ed8;
            --text: #111827;
            --border: #e5e7eb;
            --radius: 10px;
            --shadow: 0 4px 10px rgba(0,0,0,0.05);
            --container-width: 900px;
        }

        body {
            background: var(--bg);
            margin: 0;
            padding: 20px;
            font-family: "Segoe UI", sans-serif;
            color: var(--text);
        }

        .container {
            max-width: var(--container-width);
            margin: 0 auto;
        }

        h1, h2 { margin: 0 0 1rem 0; }

        .back-btn {
            display: inline-block;
            padding: 0.6rem 1rem;
            border-radius: var(--radius);
            background: var(--accent);
            color: white;
            font-weight: 900;
            font-size: 1.4rem;
            text-decoration: none;
        }
        .back-btn:hover { background: var(--accent-hover); }

        .header-row {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .card {
            background: var(--card);
            padding: 20px;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            margin-bottom: 2rem;
        }

        label {
            font-weight: 600;
        }

        input, select, textarea {
            width: 100%; /* consistent full width inside card */
            padding: 8px 10px;
            margin-top: 4px;
            border-radius: var(--radius);
            border: 1px solid var(--border);
            font-size: 1rem;
            box-sizing: border-box;
        }

        textarea {
            resize: vertical; /* vertical only */
        }

        button {
            margin-top: 15px;
            padding: 10px 20px;
            background: var(--accent);
            color: white;
            border: none;
            border-radius: var(--radius);
            cursor: pointer;
            font-weight: 600;
        }
        button:hover { background: var(--accent-hover); }

        .divider {
            height: 1px;
            background: var(--border);
            margin: 2rem 0;
        }

        .msg {
            padding: 10px;
            background: #dbeafe;
            border-left: 4px solid var(--accent);
            margin-bottom: 1.2rem;
            border-radius: var(--radius);
            font-weight: 600;
        }
    </style>
</head>

<body>
    <div class="card">
        <div class="header-row">
            <a href="farmerAdminView.html" class="back-btn">&lt;</a>
            <h1>Update Farmer</h1>
        </div>


        <% if (message != null && !message.isEmpty()) { %>
            <div class="msg"><%= esc(message) %></div>
        <% } %>

        <h2>Find Farmer</h2>

        <form method="post" action="updateFarmer.jsp">
            <label for="farmerIDLookup">Farmer ID:</label>
            <input type="number" id="farmerIDLookup" name="farmerID" required
                   value="<%= esc(farmerIdParam != null ? farmerIdParam : "") %>">

            <button type="submit" name="action" value="load">Load Farmer</button>
        </form>
    </div>

    <% if (showEditor && farmerRecord != null) { %>

    <div class="divider"></div>

    <div class="card">
        <h2>Update details for farmer #<%= farmerRecord.farmerID %></h2>

        <form method="post" action="updateFarmer.jsp" id="updateForm">
            <input type="hidden" name="farmerID" value="<%= farmerRecord.farmerID %>">
            <input type="hidden" id="formAction" name="action" value="update">

            <!-- Region -->
            <label for="regionID">Region:</label>
            <select id="regionID" name="regionID"
                    onchange="document.getElementById('formAction').value='refresh'; this.form.submit();">
                <%
                    try {
                        String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
                        String user = "root";
                        String password = "p@ssword";

                        Class.forName("com.mysql.cj.jdbc.Driver");
                        try (Connection conn = DriverManager.getConnection(url, user, password);
                             PreparedStatement ps = conn.prepareStatement(
                                 "SELECT regionID, regionName FROM Region ORDER BY regionName");
                             ResultSet rs = ps.executeQuery()) {

                            while (rs.next()) {
                                int rid = rs.getInt("regionID");
                                String regionName = rs.getString("regionName");
                                boolean sel = (selectedRegionID != null &&
                                               selectedRegionID.equals(String.valueOf(rid)));
                %>
                                <option value="<%= rid %>" <%= sel ? "selected" : "" %>>
                                    <%= esc(regionName) %>
                                </option>
                <%
                            }
                        }
                    } catch (Exception e) {
                %>
                    <option disabled>Error loading regions</option>
                <% } %>
            </select>
            <br><br>

            <!-- City -->
            <label for="cityID">City:</label>
            <select id="cityID" name="cityID" required>
                <%
                    try {
                        String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
                        String user = "root";
                        String password = "p@ssword";

                        Class.forName("com.mysql.cj.jdbc.Driver");
                        try (Connection conn = DriverManager.getConnection(url, user, password)) {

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
                                    <option value="<%= cid %>" <%= sel ? "selected" : "" %>>
                                        <%= esc(cityName) %>
                                    </option>
                <%
                                }
                            }
                            ps.close();
                        }
                    } catch (Exception e) {
                %>
                    <option disabled>Error loading cities</option>
                <% } %>
            </select>
            <br><br>

            <!-- Name -->
            <label for="name">Farmer Name:</label>
            <input type="text" id="name" name="name" required
                   value="<%= esc(farmerRecord.name != null ? farmerRecord.name : "") %>">
            <br><br>

            <!-- Contact -->
            <label for="contactNumber">Contact Number:</label>
            <input type="text" id="contactNumber" name="contactNumber"
                   value="<%= esc(farmerRecord.contactNumber != null ? farmerRecord.contactNumber : "") %>">
            <br><br>

            <!-- Email -->
            <label for="email">Email:</label>
            <input type="email" id="email" name="email"
                   value="<%= esc(farmerRecord.email != null ? farmerRecord.email : "") %>">
            <br><br>

            <!-- Address -->
            <label for="address">Address:</label>
            <textarea id="address" name="address" rows="3"><%= esc(farmerRecord.address != null ? farmerRecord.address : "") %></textarea>
            <br><br>

            <!-- Status -->
            <label for="status">Status flag:</label>
            <select id="status" name="status">
                <option value="1" <%= "1".equals(selectedStatus) ? "selected" : "" %>>Active (1)</option>
                <option value="0" <%= "0".equals(selectedStatus) ? "selected" : "" %>>Inactive (0)</option>
            </select>

            <p style="font-size:0.9rem; margin-top:6px;">
                Set the flag to 0 to deactivate access without deleting the record.
            </p>

            <button type="submit">Save Changes</button>
        </form>
    </div>

    <script>
        // Ensure "update" is the default unless refresh was triggered
        document.getElementById("updateForm").addEventListener("submit", function () {
            let f = document.getElementById("formAction");
            if (f.value !== "refresh") f.value = "update";
        });
    </script>

    <% } %>
</body>
</html>
