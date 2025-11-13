<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="client.updateClient" %>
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
    String clientIdParam = request.getParameter("clientID");

    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedClientTypeID = request.getParameter("clientTypeID");
    String selectedIsActive = request.getParameter("isActive");

    if (selectedIsActive == null || selectedIsActive.trim().isEmpty()) {
        selectedIsActive = "1";
    }

    updateClient clientRecord = null;
    boolean showEditor = false;

    if ("load".equals(action)) {
        Integer id = parseIntOrNull(clientIdParam);
        if (id == null) {
            message = "Please enter a valid numeric Client ID.";
        } else {
            try {
                clientRecord = new updateClient();
                if (clientRecord.load(id)) {
                    showEditor = true;
                    selectedRegionID = String.valueOf(clientRecord.regionID);
                    selectedCityID = String.valueOf(clientRecord.cityID);
                    selectedClientTypeID = String.valueOf(clientRecord.clientTypeID);
                    selectedIsActive = String.valueOf(clientRecord.isActive);
                    message = "Client loaded.";
                } else {
                    message = "Client not found.";
                }
            } catch (Exception e) {
                message = "Error loading client: " + e.getMessage();
            }
        }
    } else if ("refresh".equals(action) || "update".equals(action)) {
        Integer id = parseIntOrNull(clientIdParam);
        if (id == null) {
            message = "Client ID missing. Load a client first.";
        } else {
            clientRecord = new updateClient();
            clientRecord.clientID = id;
            clientRecord.clientTypeID = parseIntOrNull(selectedClientTypeID) != null ? parseIntOrNull(selectedClientTypeID) : 0;
            clientRecord.regionID = parseIntOrNull(selectedRegionID) != null ? parseIntOrNull(selectedRegionID) : 0;
            clientRecord.cityID = parseIntOrNull(selectedCityID) != null ? parseIntOrNull(selectedCityID) : 0;
            clientRecord.name = request.getParameter("name");
            clientRecord.contactNumber = request.getParameter("contactNumber");
            clientRecord.email = request.getParameter("email");
            clientRecord.address = request.getParameter("address");
            Integer parsedIsActive = parseIntOrNull(selectedIsActive);
            clientRecord.isActive = parsedIsActive != null ? parsedIsActive : 1;

            showEditor = true;

            if ("update".equals(action)) {
                try {
                    int result = clientRecord.update();
                    if (result > 0) {
                        message = "Client updated successfully.";
                        if (clientRecord.load(id)) {
                            selectedRegionID = String.valueOf(clientRecord.regionID);
                            selectedCityID = String.valueOf(clientRecord.cityID);
                            selectedClientTypeID = String.valueOf(clientRecord.clientTypeID);
                            selectedIsActive = String.valueOf(clientRecord.isActive);
                        }
                    } else {
                        message = "No changes were saved. Please verify your input.";
                    }
                } catch (Exception e) {
                    message = "Error updating client: " + e.getMessage();
                }
            }
        }
    }

    if (clientRecord == null && showEditor) {
        showEditor = false;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Update Client</title>
</head>
<body>
    <h1>Update Client</h1>

    <% if (message != null && !message.isEmpty()) { %>
        <p><strong><%= esc(message) %></strong></p>
    <% } %>

    <section>
        <h2>Find client</h2>
        <form method="post" action="updateClient.jsp">
            <label for="clientIDLookup">Client ID:</label><br>
            <input type="number" id="clientIDLookup" name="clientID" required value="<%= esc(clientIdParam != null ? clientIdParam : "") %>">
            <button type="submit" name="action" value="load">Load Client</button>
        </form>
    </section>

    <% if (showEditor && clientRecord != null) { %>
        <hr>
        <h2>Update details for client #<%= clientRecord.clientID %></h2>
        <form method="post" action="updateClient.jsp" id="updateForm">
            <input type="hidden" name="clientID" value="<%= clientRecord.clientID %>">
            <input type="hidden" name="action" id="formAction" value="update">

            <label for="clientTypeID">Client Type:</label><br>
            <select id="clientTypeID" name="clientTypeID" required>
                <%
                    try {
                        String url = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
                        String user = "root";
                        String password = "p@ssword";

                        Class.forName("com.mysql.cj.jdbc.Driver");
                        try (Connection conn = DriverManager.getConnection(url, user, password);
                             PreparedStatement ps = conn.prepareStatement(
                                 "SELECT clientTypeID, clientTypeName FROM ClientTypes ORDER BY clientTypeName");
                             ResultSet rs = ps.executeQuery()) {

                            while (rs.next()) {
                                int ctId = rs.getInt("clientTypeID");
                                String ctName = rs.getString("clientTypeName");
                                boolean sel = (selectedClientTypeID != null &&
                                               selectedClientTypeID.equals(String.valueOf(ctId)));
                %>
                                <option value="<%= ctId %>" <%= sel ? "selected" : "" %>><%= esc(ctName) %></option>
                <%
                            }
                        }
                    } catch (Exception e) {
                %>
                        <option disabled>Error loading client types</option>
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

            <label for="name">Client Name:</label><br>
            <input type="text" id="name" name="name" required
                   value="<%= esc(clientRecord.name != null ? clientRecord.name : "") %>"><br><br>

            <label for="contactNumber">Contact Number:</label><br>
            <input type="text" id="contactNumber" name="contactNumber"
                   value="<%= esc(clientRecord.contactNumber != null ? clientRecord.contactNumber : "") %>"><br><br>

            <label for="email">Email:</label><br>
            <input type="email" id="email" name="email"
                   value="<%= esc(clientRecord.email != null ? clientRecord.email : "") %>"><br><br>

            <label for="address">Address:</label><br>
            <textarea id="address" name="address" rows="3" cols="30"><%= esc(clientRecord.address != null ? clientRecord.address : "") %></textarea><br><br>

            <label for="isActive">Active flag:</label><br>
            <select id="isActive" name="isActive">
                <option value="1" <%= "1".equals(selectedIsActive) ? "selected" : "" %>>Active (1)</option>
                <option value="0" <%= "0".equals(selectedIsActive) ? "selected" : "" %>>Inactive (0)</option>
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
