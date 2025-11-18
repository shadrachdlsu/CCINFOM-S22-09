<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.addFarmer" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Farmer</title>
</head>
<body>

<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedFarmerTypeID = request.getParameter("farmerTypeID");

    if ("save".equals(action)) {
        try {
            addFarmer farmer = new addFarmer();

            farmer.farmerTypeID  = Integer.parseInt(selectedFarmerTypeID);
            farmer.cityID        = Integer.parseInt(selectedCityID);
            farmer.name          = request.getParameter("name");
            farmer.contactNumber = request.getParameter("contactNumber");
            farmer.email         = request.getParameter("email");
            farmer.address       = request.getParameter("address");

            int result = farmer.register_farmer();

            if (result > 0) {
                message = "Farmer registered successfully!";
            } else {
                message = "Farmer registration failed. Please check your input or database.";
            }

        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }
    }
%>

<h1>Add New Farmer</h1>

<% if (message != null && !message.isEmpty()) { %>
    <p><strong><%= message %></strong></p>
<% } %>

<form method="post" action="farmerAdd.jsp">

    <!-- Farmer Type dropdown -->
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
                        <option value="<%= ctId %>" <%= sel ? "selected" : "" %>><%= ctName %></option>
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
    <!-- Region dropdown -->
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

    <label for="name">Farmer Name:</label><br>
    <input type="text" id="name" name="name" required><br><br>

    <label for="contactNumber">Contact Number:</label><br>
    <input type="text" id="contactNumber" name="contactNumber"><br><br>

    <label for="email">Email:</label><br>
    <input type="email" id="email" name="email"><br><br>

    <label for="address">Address:</label><br>
    <textarea id="address" name="address" rows="3" cols="30"></textarea><br><br>

    <!-- 🔹 Save button (action = save) -->
    <button type="submit" name="action" value="save">Save Farmer</button>
</form>

</body>
</html>
