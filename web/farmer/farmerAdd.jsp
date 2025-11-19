<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.addFarmer" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Farmer</title>

    <style>
        :root {
            --background: #f2f7ff;
            --foreground: #1e1e2f;
            --accent: #4a6cf7;
            --accent-hover: #3d58c8;
            --card: #ffffff;
            --border: #dcdcec;
        }

        body {
            margin: 0;
            padding: 0;
            font-family: 'Segoe UI', sans-serif;
            background: var(--background);
            color: var(--foreground);
        }

        header {
            background: var(--card);
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--border);
        }

        h1 {
            margin: 0;
            font-size: 1.7rem;
            font-weight: 700;
        }

        .container {
            max-width: 900px;
            margin: 2rem auto;
            background: var(--card);
            padding: 2rem;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }

        .back-btn {
            display: inline-block;
            padding: 0.6rem 1rem;
            border-radius: 10px;
            background: var(--accent);
            color: #fff;
            font-weight: 700;
            font-size: 1.4rem;
            text-decoration: none;
        }

        label {
            font-weight: 600;
        }

        select,
        input,
        textarea {
            width: 100%; /* fill container naturally */
            padding: 0.6rem;
            margin-top: 0.3rem;
            border: 1px solid var(--border);
            border-radius: 6px;
            background: #fff;
            font-size: 1rem;
            box-sizing: border-box;
        }

        textarea {
            resize: vertical; /* only vertical resizing */
        }

        button {
            padding: 0.7rem 1.2rem;
            margin-top: 1rem;
            background: var(--accent);
            color: #fff;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
        }

        button:hover {
            background: var(--accent-hover);
        }

        .message {
            margin-bottom: 1rem;
            padding: 0.8rem;
            border-radius: 8px;
            background: #e8efff;
            font-weight: 600;
        }
    </style>

</head>

<body>


<div class="container">
    <div style="display:flex; align-items:center; gap:1rem;">
        <a href="farmerAdminView.html" class="back-btn">&lt;</a>
        <h1>Add Farmer</h1>
    </div>
    <br>
<%
    String message = "";
    String action = request.getParameter("action");
    String selectedRegionID = request.getParameter("regionID");
    String selectedCityID   = request.getParameter("cityID");

    if ("save".equals(action)) {
        try {
            addFarmer farmer = new addFarmer();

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

<% if (message != null && !message.isEmpty()) { %>
    <div class="message"><%= message %></div>
<% } %>


<form method="post" action="farmerAdd.jsp">

    <!-- Region dropdown -->
    <label for="regionID">Region</label>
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


    <!-- City dropdown -->
    <label for="cityID">City</label>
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


    <label for="name">Farmer Name</label>
    <input type="text" id="name" name="name" required>

    <br><br>

    <label for="contactNumber">Contact Number</label>
    <input type="text" id="contactNumber" name="contactNumber">

    <br><br>

    <label for="email">Email</label>
    <input type="email" id="email" name="email">

    <br><br>

    <label for="address">Address</label>
    <textarea id="address" name="address" rows="3"></textarea>

    <br><br>

    <button type="submit" name="action" value="save">Save Farmer</button>
</form>

</div>

</body>
</html>
