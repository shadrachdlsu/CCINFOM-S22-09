<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="logistics.updateLogistics" %>
<%@ page import="java.sql.*" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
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
    String logisticIdParam = request.getParameter("logisticID");

    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedVehicleTypeID = request.getParameter("vehicleTypeID");
    String selectedStatus   = request.getParameter("status");

    if (selectedStatus == null || selectedStatus.trim().isEmpty()) {
        selectedStatus = "1";
    }

    updateLogistics record = null;
    boolean showEditor = false;

    if ("load".equals(action)) {
        Integer id = parseIntOrNull(logisticIdParam);
        if (id == null) {
            message = "Please enter a valid numeric Logistics ID.";
        } else {
            try {
                record = new updateLogistics();
                if (record.load(id)) {
                    showEditor = true;
                    selectedRegionID = String.valueOf(record.regionID);
                    selectedCityID = String.valueOf(record.cityID);
                    selectedVehicleTypeID = String.valueOf(record.vehicleTypeID);
                    selectedStatus = String.valueOf(record.status);
                    message = "Logistics loaded.";
                } else {
                    message = "Logistics record not found.";
                }
            } catch (Exception e) {
                message = "Error loading logistics: " + e.getMessage();
            }
        }
    } else if ("refresh".equals(action) || "update".equals(action)) {
        Integer id = parseIntOrNull(logisticIdParam);
        if (id == null) {
            message = "Logistics ID missing. Load a record first.";
        } else {
            record = new updateLogistics();
            record.logisticID = id;
            record.cityID = parseIntOrNull(selectedCityID) != null ? parseIntOrNull(selectedCityID) : 0;
            record.vehicleTypeID = parseIntOrNull(selectedVehicleTypeID) != null ? parseIntOrNull(selectedVehicleTypeID) : 0;
            record.licensePlate = request.getParameter("licensePlate");
            record.contactPerson = request.getParameter("contactPerson");
            record.contactNumber = request.getParameter("contactNumber");
            record.email = request.getParameter("email");
            record.address = request.getParameter("address");
            Integer parsedStatus = parseIntOrNull(selectedStatus);
            record.status = parsedStatus != null ? parsedStatus : 1;

            showEditor = true;

            if ("update".equals(action)) {
                try {
                    int result = record.update();
                    if (result > 0) {
                        message = "Logistics updated successfully.";
                        if (record.load(id)) {
                            selectedRegionID = String.valueOf(record.regionID);
                            selectedCityID = String.valueOf(record.cityID);
                            selectedVehicleTypeID = String.valueOf(record.vehicleTypeID);
                            selectedStatus = String.valueOf(record.status);
                        }
                    } else {
                        message = "No changes were saved. Please verify your input.";
                    }
                } catch (Exception e) {
                    message = "Error updating logistics: " + e.getMessage();
                }
            }
        }
    }

    if (record == null && showEditor) {
        showEditor = false;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Logistics</title>
</head>
<body>
    <h1>Update Logistics</h1>

    <% if (message != null && !message.isEmpty()) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <section>
        <h2>Find logistics record</h2>
        <form method="post" action="updateLogistics.jsp">
            <label for="logisticIDLookup">Logistics ID:</label><br>
            <input type="number" id="logisticIDLookup" name="logisticID" required value="<%= esc(logisticIdParam != null ? logisticIdParam : "") %>">
            <button type="submit" name="action" value="load">Load</button>
        </form>
    </section>

    <% if (showEditor && record != null) { %>
        <hr>
        <h2>Update details for logistics #<%= record.logisticID %></h2>
        <form method="post" action="updateLogistics.jsp" id="updateForm">
            <input type="hidden" name="logisticID" value="<%= record.logisticID %>">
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

            <label for="vehicleTypeID">Vehicle Type:</label><br>
            <select id="vehicleTypeID" name="vehicleTypeID" required>
                <%
                    try {
                        String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
                        String user = "root";
                        String password = "p@ssword";

                        Class.forName("com.mysql.cj.jdbc.Driver");
                        try (Connection conn = DriverManager.getConnection(url, user, password);
                             PreparedStatement ps = conn.prepareStatement(
                                 "SELECT vehicleTypeID, vehicleTypeName FROM VehicleTypes ORDER BY vehicleTypeName");
                             ResultSet rs = ps.executeQuery()) {

                            while (rs.next()) {
                                int vtId = rs.getInt("vehicleTypeID");
                                String vtName = rs.getString("vehicleTypeName");
                                boolean sel = (selectedVehicleTypeID != null &&
                                               selectedVehicleTypeID.equals(String.valueOf(vtId)));
                %>
                                <option value="<%= vtId %>" <%= sel ? "selected" : "" %>><%= esc(vtName) %></option>
                <%
                            }
                        }
                    } catch (Exception e) {
                %>
                        <option disabled>Error loading vehicle types</option>
                <%
                    }
                %>
            </select>
            <br><br>

            <label for="licensePlate">License Plate:</label><br>
            <input type="text" id="licensePlate" name="licensePlate" required
                   value="<%= esc(record.licensePlate != null ? record.licensePlate : "") %>"><br><br>

            <label for="contactPerson">Contact Person:</label><br>
            <input type="text" id="contactPerson" name="contactPerson"
                   value="<%= esc(record.contactPerson != null ? record.contactPerson : "") %>"><br><br>

            <label for="contactNumber">Contact Number:</label><br>
            <input type="text" id="contactNumber" name="contactNumber"
                   value="<%= esc(record.contactNumber != null ? record.contactNumber : "") %>"><br><br>

            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email"
                   value="<%= esc(record.email != null ? record.email : "") %>"><br><br>

            <label for="address">Address:</label><br>
            <textarea id="address" name="address" rows="3" cols="30"><%= esc(record.address != null ? record.address : "") %></textarea><br><br>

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
