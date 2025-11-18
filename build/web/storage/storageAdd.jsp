<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="storage.addStorage" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Storage</title>
</head>
<body>
<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");

    if ("save".equals(action)) {
        try {
            addStorage storage = new addStorage();
            storage.cityID        = Integer.parseInt(selectedCityID);
            storage.companyName   = request.getParameter("companyName");
            storage.contactPerson = request.getParameter("contactPerson");
            storage.contactNumber = request.getParameter("contactNumber");
            storage.email         = request.getParameter("email");
            storage.address       = request.getParameter("address");

            int result = storage.register_storage();
            message = (result > 0) ? "Storage registered successfully!" :
                                     "Storage registration failed. Please check your input or database.";
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }
    }
%>

<h1>Add New Storage</h1>

<% if (message != null && !message.isEmpty()) { %>
    <p><strong><%= message %></strong></p>
<% } %>

<form method="post" action="storageAdd.jsp">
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

    <label for="companyName">Company Name:</label><br>
    <input type="text" id="companyName" name="companyName" required><br><br>

    <label for="contactPerson">Contact Person:</label><br>
    <input type="text" id="contactPerson" name="contactPerson"><br><br>

    <label for="contactNumber">Contact Number:</label><br>
    <input type="text" id="contactNumber" name="contactNumber"><br><br>

    <label for="email">Email:</label><br>
    <input type="email" id="email" name="email"><br><br>

    <label for="address">Address:</label><br>
    <textarea id="address" name="address" rows="3" cols="30"></textarea><br><br>

    <button type="submit" name="action" value="save">Save Storage</button>
</form>

</body>
</html>
