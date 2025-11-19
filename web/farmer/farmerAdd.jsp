<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.addFarmer" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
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

    if ("save".equals(action)) {
        List<String> missing = new ArrayList<>();
        String regionVal = selectedRegionID != null ? selectedRegionID.trim() : "";
        String cityVal = selectedCityID != null ? selectedCityID.trim() : "";
        String nameVal = request.getParameter("name");
        String contactVal = request.getParameter("contactNumber");
        String emailVal = request.getParameter("email");
        String addressVal = request.getParameter("address");

        if (regionVal.isEmpty()) missing.add("Region");
        if (cityVal.isEmpty()) missing.add("City");
        if (nameVal == null || nameVal.trim().isEmpty()) missing.add("Farmer name");
        if (contactVal == null || contactVal.trim().isEmpty()) missing.add("Contact number");
        if (emailVal == null || emailVal.trim().isEmpty()) missing.add("Email");
        if (addressVal == null || addressVal.trim().isEmpty()) missing.add("Address");

        if (!missing.isEmpty()) {
            message = "Please provide: " + String.join(", ", missing);
        } else {
            try {
                addFarmer farmer = new addFarmer();

                farmer.cityID        = Integer.parseInt(cityVal);
                farmer.name          = nameVal.trim();
                farmer.contactNumber = contactVal.trim();
                farmer.email         = emailVal.trim();
                farmer.address       = addressVal.trim();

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
    }
%>

<h1>Add New Farmer</h1>

<% if (message != null && !message.isEmpty()) { %>
    <p><strong><%= message %></strong></p>
<% } %>

<form method="post" action="farmerAdd.jsp">

    <!-- Region dropdown -->
    <label for="regionID">Region:</label><br>
    <select id="regionID" name="regionID" onchange="this.form.submit()" required>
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
    <input type="text" id="contactNumber" name="contactNumber" required><br><br>

    <label for="email">Email:</label><br>
    <input type="email" id="email" name="email" required><br><br>

    <label for="address">Address:</label><br>
    <textarea id="address" name="address" rows="3" cols="30" required></textarea><br><br>

    <!-- 🔹 Save button (action = save) -->
    <button type="submit" name="action" value="save">Save Farmer</button>
</form>

</body>
</html>
