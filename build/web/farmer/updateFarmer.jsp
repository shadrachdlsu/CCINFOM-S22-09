<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.updateFarmer" %>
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
    String farmerIdParam = request.getParameter("farmerID");

    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedFarmerTypeID = request.getParameter("farmerTypeID");
    String selectedStatus = request.getParameter("status");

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
                    selectedCityID = String.valueOf(farmerRecord.cityID);
                    selectedFarmerTypeID = String.valueOf(farmerRecord.farmerTypeID);
                    selectedStatus = String.valueOf(farmerRecord.status);
                    message = "Farmer loaded.";
                } else {
                    message = "Farmer not found.";
                }
            } catch (Exception e) {
                message = "Error loading farmer: " + e.getMessage();
            }
        }
    } else if ("refresh".equals(action) || "update".equals(action)) {
        Integer id = parseIntOrNull(farmerIdParam);
        if (id == null) {
            message = "Farmer ID missing. Load a farmer first.";
        } else {
            farmerRecord = new updateFarmer();
            farmerRecord.farmerID = id;
            farmerRecord.farmerTypeID = parseIntOrNull(selectedFarmerTypeID) != null ? parseIntOrNull(selectedFarmerTypeID) : 0;
            farmerRecord.regionID = parseIntOrNull(selectedRegionID) != null ? parseIntOrNull(selectedRegionID) : 0;
            farmerRecord.cityID = parseIntOrNull(selectedCityID) != null ? parseIntOrNull(selectedCityID) : 0;
            farmerRecord.name = request.getParameter("name");
            farmerRecord.contactNumber = request.getParameter("contactNumber");
            farmerRecord.email = request.getParameter("email");
            farmerRecord.address = request.getParameter("address");
            Integer parsedStatus = parseIntOrNull(selectedStatus);
            farmerRecord.status = parsedStatus != null ? parsedStatus : 1;

            showEditor = true;

            if ("update".equals(action)) {
                try {
                    int result = farmerRecord.update();
                    if (result > 0) {
                        message = "Farmer updated successfully.";
                        if (farmerRecord.load(id)) {
                            selectedRegionID = String.valueOf(farmerRecord.regionID);
                            selectedCityID = String.valueOf(farmerRecord.cityID);
                            selectedFarmerTypeID = String.valueOf(farmerRecord.farmerTypeID);
                            selectedStatus = String.valueOf(farmerRecord.status);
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
</head>
<body>
    <h1>Update Farmer</h1>

    <% if (message != null && !message.isEmpty()) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <section>
        <h2>Find farmer</h2>
        <form method="post" action="updateFarmer.jsp">
            <label for="farmerIDLookup">Farmer ID:</label><br>
            <input type="number" id="farmerIDLookup" name="farmerID" required value="<%= esc(farmerIdParam != null ? farmerIdParam : "") %>">
            <button type="submit" name="action" value="load">Load Farmer</button>
        </form>
    </section>

    <% if (showEditor && farmerRecord != null) { %>
        <hr>
        <h2>Update details for farmer #<%= farmerRecord.farmerID %></h2>
        <form method="post" action="updateFarmer.jsp" id="updateForm">
            <input type="hidden" name="farmerID" value="<%= farmerRecord.farmerID %>">
            <input type="hidden" name="action" id="formAction" value="update">

            <label for="farmerTypeID">Farmer Type:</label><br>
            <select id="farmerTypeID" name="farmerTypeID" required>
                <%
                    try {
                        String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
                        String user = "root";
                        String password = "p@ssword";

                        Class.forName("com.mysql.cj.jdbc.Driver");
                        try (Connection conn = DriverManager.getConnection(url, user, password);
                             PreparedStatement ps = conn.prepareStatement(
                                 "SELECT farmerTypeID, farmerTypeName FROM FarmerTypes ORDER BY farmerTypeName");
                             ResultSet rs = ps.executeQuery()) {

                            while (rs.next()) {
                                int ctId = rs.getInt("farmerTypeID");
                                String ctName = rs.getString("farmerTypeName");
                                boolean sel = (selectedFarmerTypeID != null &&
                                               selectedFarmerTypeID.equals(String.valueOf(ctId)));
                %>
                                <option value="<%= ctId %>" <%= sel ? "selected" : "" %>><%= esc(ctName) %></option>
                <%
                            }
                        }
                    } catch (Exception e) {
                %>
                        <option disabled>Error loading farmer types</option>
                <%
                    }
                %>
            </select>
            <br><br>

            <label for="regionID">Region:</label><br>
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
            <br><br>

            <label for="cityID">City:</label><br>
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
            <br><br>

            <label for="name">Farmer Name:</label><br>
            <input type="text" id="name" name="name" required
                   value="<%= esc(farmerRecord.name != null ? farmerRecord.name : "") %>"><br><br>

            <label for="contactNumber">Contact Number:</label><br>
            <input type="text" id="contactNumber" name="contactNumber"
                   value="<%= esc(farmerRecord.contactNumber != null ? farmerRecord.contactNumber : "") %>"><br><br>

            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email"
                   value="<%= esc(farmerRecord.email != null ? farmerRecord.email : "") %>"><br><br>

            <label for="address">Address:</label><br>
            <textarea id="address" name="address" rows="3" cols="30"><%= esc(farmerRecord.address != null ? farmerRecord.address : "") %></textarea><br><br>

            <label for="status">Status flag:</label><br>
            <select id="status" name="status">
                <option value="1" <%= "1".equals(selectedStatus) ? "selected" : "" %>>Active (1)</option>
                <option value="0" <%= "0".equals(selectedStatus) ? "selected" : "" %>>Inactive (0)</option>
            </select>
            <p>Set the flag to 0 to deactivate access without deleting the record.</p>

            <button type="submit" onclick="document.getElementById('formAction').value='update';">Save Changes</button>
        </form>
        <script>
            (function () {
                var form = document.getElementById('updateForm');
                var actionField = document.getElementById('formAction');
                if (form && actionField) {
                    form.addEventListener('submit', function () {
                        if (actionField.value !== 'refresh') {
                            actionField.value = 'update';
                        }
                    });
                }
            })();
        </script>
    <% } %>
</body>
</html>
