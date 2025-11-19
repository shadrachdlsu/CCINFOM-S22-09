<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="storage.addStorage" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Add Storage</title>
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
            font-size:1.5rem;
            text-decoration:none;
            font-weight:700;
        }
        h1 { margin:0; }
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
            margin-bottom:1rem;
            padding:0.9rem 1rem;
            border-radius:var(--radius);
            border-left:4px solid var(--accent);
            background:#dbeafe;
        }
    </style>
</head>
<body>
<div class="card">
    <div class="header">
        <a class="back" href="storageRead.jsp">&lt;</a>
        <div>
            <h1>Add storage</h1>
            <p style="margin:0; color:var(--muted);">Register a new storage partner for the network.</p>
        </div>
    </div>
<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");

    if ("save".equals(action)) {
        List<String> missing = new ArrayList<>();
        String regionVal = selectedRegionID != null ? selectedRegionID.trim() : "";
        String cityVal = selectedCityID != null ? selectedCityID.trim() : "";
        String companyVal = request.getParameter("companyName");
        String contactPersonVal = request.getParameter("contactPerson");
        String contactVal = request.getParameter("contactNumber");
        String emailVal = request.getParameter("email");
        String addressVal = request.getParameter("address");

        if (regionVal.isEmpty()) missing.add("Region");
        if (cityVal.isEmpty()) missing.add("City");
        if (companyVal == null || companyVal.trim().isEmpty()) missing.add("Company name");
        if (contactPersonVal == null || contactPersonVal.trim().isEmpty()) missing.add("Contact person");
        if (contactVal == null || contactVal.trim().isEmpty()) missing.add("Contact number");
        if (emailVal == null || emailVal.trim().isEmpty()) missing.add("Email");
        if (addressVal == null || addressVal.trim().isEmpty()) missing.add("Address");

        if (!missing.isEmpty()) {
            message = "Please provide: " + String.join(", ", missing);
        } else {
            try {
                addStorage storage = new addStorage();
                storage.cityID        = Integer.parseInt(cityVal);
                storage.companyName   = companyVal.trim();
                storage.contactPerson = contactPersonVal.trim();
                storage.contactNumber = contactVal.trim();
                storage.email         = emailVal.trim();
                storage.address       = addressVal.trim();

                int result = storage.register_storage();
                message = (result > 0) ? "Storage registered successfully!" :
                                         "Storage registration failed. Please check your input.";
            } catch (Exception e) {
                message = "Error: " + e.getMessage();
            }
        }
    }
%>
<% if (message != null && !message.isEmpty()) { %>
    <div class="message"><%= message %></div>
<% } %>

<form method="post" action="storageAdd.jsp">
    <label for="regionID">Region</label>
    <select id="regionID" name="regionID" onchange="this.form.submit()" required>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(
                         "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                         "root","p@ssword");
                     PreparedStatement ps = conn.prepareStatement("SELECT regionID, regionName FROM Region ORDER BY regionName");
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int rid = rs.getInt("regionID");
                        String regionName = rs.getString("regionName");
                        boolean sel = (selectedRegionID != null && selectedRegionID.equals(String.valueOf(rid)));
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
                        ps = conn.prepareStatement("SELECT cityID, cityName FROM City WHERE regionID = ? ORDER BY cityName");
                        ps.setInt(1, Integer.parseInt(selectedRegionID));
                    } else {
                        ps = conn.prepareStatement("SELECT cityID, cityName FROM City ORDER BY cityName");
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            int cid = rs.getInt("cityID");
                            String cityName = rs.getString("cityName");
                            boolean sel = (selectedCityID != null && selectedCityID.equals(String.valueOf(cid)));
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

    <label for="companyName">Company name</label>
    <input type="text" id="companyName" name="companyName" required>

    <label for="contactPerson">Contact person</label>
    <input type="text" id="contactPerson" name="contactPerson" required>

    <label for="contactNumber">Contact number</label>
    <input type="text" id="contactNumber" name="contactNumber" required>

    <label for="email">Email</label>
    <input type="email" id="email" name="email" required>

    <label for="address">Address</label>
    <textarea id="address" name="address" rows="3" required></textarea>

    <button type="submit" name="action" value="save">Save storage</button>
</form>
</div>
</body>
</html>
