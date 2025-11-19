<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="logistics.addLogistics" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Logistics</title>
</head>
<body>
<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");
    String selectedVehicleTypeID = request.getParameter("vehicleTypeID");

    if ("save".equals(action)) {
        List<String> missing = new ArrayList<>();
        String regionVal = selectedRegionID != null ? selectedRegionID.trim() : "";
        String cityVal = selectedCityID != null ? selectedCityID.trim() : "";
        String vehicleTypeVal = selectedVehicleTypeID != null ? selectedVehicleTypeID.trim() : "";
        String licenseVal = request.getParameter("licensePlate");
        String contactPersonVal = request.getParameter("contactPerson");
        String contactVal = request.getParameter("contactNumber");
        String emailVal = request.getParameter("email");
        String addressVal = request.getParameter("address");

        if (regionVal.isEmpty()) missing.add("Region");
        if (cityVal.isEmpty()) missing.add("City");
        if (vehicleTypeVal.isEmpty()) missing.add("Vehicle type");
        if (licenseVal == null || licenseVal.trim().isEmpty()) missing.add("License plate");
        if (contactPersonVal == null || contactPersonVal.trim().isEmpty()) missing.add("Contact person");
        if (contactVal == null || contactVal.trim().isEmpty()) missing.add("Contact number");
        if (emailVal == null || emailVal.trim().isEmpty()) missing.add("Email");
        if (addressVal == null || addressVal.trim().isEmpty()) missing.add("Address");

        if (!missing.isEmpty()) {
            message = "Please provide: " + String.join(", ", missing);
        } else {
            try {
                addLogistics rec = new addLogistics();
                rec.cityID        = Integer.parseInt(cityVal);
                rec.vehicleTypeID = Integer.parseInt(vehicleTypeVal);
                rec.licensePlate  = licenseVal.trim();
                rec.contactPerson = contactPersonVal.trim();
                rec.contactNumber = contactVal.trim();
                rec.email         = emailVal.trim();
                rec.address       = addressVal.trim();

                int result = rec.register_logistics();
                message = (result > 0) ? "Logistics record created successfully!" :
                                         "Logistics creation failed. Please check your input or database.";
            } catch (Exception e) {
                message = "Error: " + e.getMessage();
            }
        }
    }
%>

<h1>Add New Logistics</h1>

<% if (message != null && !message.isEmpty()) { %>
    <p><strong><%= message %></strong></p>
<% } %>

<form method="post" action="logisticsAdd.jsp">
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
                        <option value="<%= vtId %>" <%= sel ? "selected" : "" %>><%= vtName %></option>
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
    <input type="text" id="licensePlate" name="licensePlate" required><br><br>

    <label for="contactPerson">Contact Person:</label><br>
    <input type="text" id="contactPerson" name="contactPerson" required><br><br>

    <label for="contactNumber">Contact Number:</label><br>
    <input type="text" id="contactNumber" name="contactNumber" required><br><br>

    <label for="email">Email:</label><br>
    <input type="email" id="email" name="email" required><br><br>

    <label for="address">Address:</label><br>
    <textarea id="address" name="address" rows="3" cols="30" required></textarea><br><br>

    <button type="submit" name="action" value="save">Save Logistics</button>
</form>

</body>
</html>
