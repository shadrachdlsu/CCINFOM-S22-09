<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="client.addClient" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Client</title>

    <style>
        :root {
            --background: #f5f7fa;
            --card: #ffffff;
            --accent: #2563eb;
            --accent-hover: #1d4ed8;
            --text: #111827;
            --border: #e5e7eb;
            --radius: 10px;
            --shadow: 0 4px 10px rgba(0,0,0,0.05);
        }

        body {
            margin: 0;
            padding: 20px 40px;
            font-family: "Segoe UI", sans-serif;
            background: var(--background);
            color: var(--text);
        }

        h1 {
            margin: 0 0 1.5rem 0;
        }

        .header-row {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }

        .back-btn {
            display: inline-block;
            padding: 0.6rem 1rem;
            border-radius: var(--radius);
            background: var(--accent);
            color: white;
            font-weight: 900;
            font-size: 1.4rem;
            text-decoration: none;
        }

        .back-btn:hover {
            background: var(--accent-hover);
        }

        .container {
            max-width: 900px;
            background: var(--card);
            padding: 2rem;
            border-radius: var(--radius);
            box-shadow: var(--shadow);
        }

        label {
            font-weight: 600;
        }

        input, select, textarea {
            width: 100%;
            padding: 8px 10px;
            margin-top: 4px;
            border-radius: var(--radius);
            border: 1px solid var(--border);
            font-size: 1rem;
        }

        button {
            margin-top: 15px;
            padding: 10px 20px;
            background: var(--accent);
            color: white;
            border: none;
            border-radius: var(--radius);
            cursor: pointer;
            font-weight: 600;
        }

        button:hover {
            background: var(--accent-hover);
        }

        .msg {
            padding: 10px;
            background: #dbeafe;
            border-left: 4px solid var(--accent);
            margin-bottom: 1.2rem;
            border-radius: var(--radius);
            font-weight: 600;
        }
    </style>
</head>
<body>

<div class="container">

<div class="header-row">
    <a href="clientAdminView.html" class="back-btn">&lt;</a>
    <h1>Add Client</h1>
</div>
    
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
            message = "Error: " + e.getMessage();
        }
    }
%>

<% if (message != null && !message.isEmpty()) { %>
    <div class="msg"><%= message %></div>
<% } %>

<form method="post" action="clientAdd.jsp">

    <label for="clientTypeID">Client Type:</label>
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

    <label for="regionID">Region:</label>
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

    <label for="cityID">City:</label>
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

    <label for="name">Client Name:</label>
    <input type="text" id="name" name="name" required>
    <br><br>

    <label for="contactNumber">Contact Number:</label>
    <input type="text" id="contactNumber" name="contactNumber">
    <br><br>

    <label for="email">Email:</label>
    <input type="email" id="email" name="email">
    <br><br>

    <label for="address">Address:</label>
    <textarea id="address" name="address" rows="3"></textarea>
    <br><br>

    <button type="submit" name="action" value="save">Save Client</button>
</form>

</div>
</body>
</html>
