<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="logistics.addLogistics" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Logistics</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        :root {
            --background: #f5f7fb;
            --card: #ffffff;
            --text: #0f172a;
            --muted: #6b7280;
            --accent: #2563eb;
            --border: #e5e7eb;
            --radius: 12px;
            --shadow: 0 22px 60px rgba(15, 23, 42, 0.15);
        }
        body {
            margin:0;
            min-height:100vh;
            display:flex;
            justify-content:center;
            padding:2.5rem 1.5rem;
            background:var(--background);
            font-family:"Segoe UI", system-ui, sans-serif;
            color:var(--text);
        }
        .card {
            width:min(920px,100%);
            background:var(--card);
            border-radius:24px;
            padding:2.4rem;
            box-shadow:var(--shadow);
            border:1px solid var(--border);
        }
        .header {
            display:flex;
            align-items:center;
            gap:1rem;
            margin-bottom:1.5rem;
        }
        .back {
            display:inline-flex;
            align-items:center;
            justify-content:center;
            width:46px;
            height:46px;
            border-radius:12px;
            background:var(--accent);
            color:#fff;
            text-decoration:none;
            font-weight:700;
            font-size:1.5rem;
        }
        h1 { margin:0; }
        p.muted { margin:0; color:var(--muted); }
        label {
            display:block;
            font-weight:600;
            margin-top:1rem;
        }
        input, select, textarea {
            width:100%;
            border-radius:var(--radius);
            border:1px solid var(--border);
            padding:0.7rem 0.9rem;
            margin-top:0.35rem;
            font-size:1rem;
        }
        textarea { resize:vertical; }
        button {
            margin-top:1.5rem;
            border:none;
            border-radius:var(--radius);
            background:var(--accent);
            color:#fff;
            padding:0.9rem 1.5rem;
            font-weight:600;
            cursor:pointer;
        }
        .message {
            padding:0.9rem 1rem;
            border-radius:var(--radius);
            background:#dbeafe;
            border-left:4px solid var(--accent);
            margin-bottom:1rem;
        }
    </style>
</head>
<body>
<div class="card">
    <div class="header">
        <a class="back" href="logisticsRead.jsp">&lt;</a>
        <div>
            <h1>Add logistics</h1>
            <p class="muted">Register a new logistics partner and vehicle.</p>
        </div>
    </div>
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
<% if (message != null && !message.isEmpty()) { %>
    <div class="message"><%= message %></div>
<% } %>

<form method="post" action="logisticsAdd.jsp">
    <label for="regionID">Region</label>
    <select id="regionID" name="regionID" onchange="this.form.submit()" required>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(
                         "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                         "root","p@ssword");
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

    <label for="cityID">City</label>
    <select id="cityID" name="cityID" required>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(
                         "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                         "root","p@ssword")) {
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

    <label for="vehicleTypeID">Vehicle type</label>
    <select id="vehicleTypeID" name="vehicleTypeID" required>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(
                         "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                         "root","p@ssword");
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

    <label for="licensePlate">License plate</label>
    <input type="text" id="licensePlate" name="licensePlate" required>

    <label for="contactPerson">Contact person</label>
    <input type="text" id="contactPerson" name="contactPerson" required>

    <label for="contactNumber">Contact number</label>
    <input type="text" id="contactNumber" name="contactNumber" required>

    <label for="email">Email</label>
    <input type="email" id="email" name="email" required>

    <label for="address">Address</label>
    <textarea id="address" name="address" rows="3" required></textarea>

    <button type="submit" name="action" value="save">Save logistics</button>
</form>
</div>
</body>
</html>
