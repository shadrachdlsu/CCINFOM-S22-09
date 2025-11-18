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
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Storage</title>
</head>
<body>
    <h1>Update Storage</h1>

    <% if (message != null && !message.isEmpty()) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <section>
        <h2>Find storage</h2>
        <form method="post" action="updateStorage.jsp">
            <label for="storageIDLookup">Storage ID:</label><br>
            <input type="number" id="storageIDLookup" name="storageID" required value="<%= esc(storageIdParam != null ? storageIdParam : "") %>">
            <button type="submit" name="action" value="load">Load Storage</button>
        </form>
    </section>

    <% if (showEditor && storageRecord != null) { %>
        <hr>
        <h2>Update details for storage #<%= storageRecord.storageID %></h2>
        <form method="post" action="updateStorage.jsp" id="updateForm">
            <input type="hidden" name="storageID" value="<%= storageRecord.storageID %>">
            <input type="hidden" name="action" id="formAction" value="update">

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

            <label for="companyName">Company Name:</label><br>
            <input type="text" id="companyName" name="companyName" required
                   value="<%= esc(storageRecord.companyName != null ? storageRecord.companyName : "") %>"><br><br>

            <label for="contactPerson">Contact Person:</label><br>
            <input type="text" id="contactPerson" name="contactPerson"
                   value="<%= esc(storageRecord.contactPerson != null ? storageRecord.contactPerson : "") %>"><br><br>

            <label for="contactNumber">Contact Number:</label><br>
            <input type="text" id="contactNumber" name="contactNumber"
                   value="<%= esc(storageRecord.contactNumber != null ? storageRecord.contactNumber : "") %>"><br><br>

            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email"
                   value="<%= esc(storageRecord.email != null ? storageRecord.email : "") %>"><br><br>

            <label for="address">Address:</label><br>
            <textarea id="address" name="address" rows="3" cols="30"><%= esc(storageRecord.address != null ? storageRecord.address : "") %></textarea><br><br>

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
