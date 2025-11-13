<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="client.addClient" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Client</title>
</head>
<body>

<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedClientTypeID = request.getParameter("clientTypeID");

    if ("save".equals(action)) {
        try {
            addClient client = new addClient();

            client.clientTypeID  = Integer.parseInt(selectedClientTypeID);
            client.cityID        = Integer.parseInt(selectedCityID);
            client.name          = request.getParameter("name");
            client.contactNumber = request.getParameter("contactNumber");
            client.email         = request.getParameter("email");
            client.address       = request.getParameter("address");

            int result = client.register_client();

            if (result > 0) {
                message = "Client registered successfully!";
            } else {
                message = "Client registration failed. Please check your input or database.";
            }

        } catch (Exception e) {
            message = "⚠ Error: " + e.getMessage();
        }
    }
%>

<h1>Add New Client</h1>

<% if (message != null && !message.isEmpty()) { %>
    <p><strong><%= message %></strong></p>
<% } %>

<form method="post" action="addClient.jsp">

    <!-- Client Type dropdown -->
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
                        <option value="<%= ctId %>" <%= sel ? "selected" : "" %>><%= ctName %></option>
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
    <!-- 🔹 Region dropdown -->
    <label for="regionID">Region:</label><br>
    <select id="regionID" name="regionID" onchange="this.form.submit()">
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
                        <option value="<%= rid %>" <%= sel ? "selected" : "" %>><%= regionName %></option>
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
    

    <!-- 🔹 City dropdown -->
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
                            <option value="<%= cid %>" <%= sel ? "selected" : "" %>><%= cityName %></option>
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
    <input type="text" id="name" name="name" required><br><br>

    <label for="contactNumber">Contact Number:</label><br>
    <input type="text" id="contactNumber" name="contactNumber"><br><br>

    <label for="email">Email:</label><br>
    <input type="email" id="email" name="email"><br><br>

    <label for="address">Address:</label><br>
    <textarea id="address" name="address" rows="3" cols="30"></textarea><br><br>

    <!-- 🔹 Save button (action = save) -->
    <button type="submit" name="action" value="save">Save Client</button>
</form>

</body>
</html>
