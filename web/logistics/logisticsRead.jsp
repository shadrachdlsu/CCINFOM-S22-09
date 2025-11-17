<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="logistics.readLogistics" %>
<%@ page import="java.util.*" %>
<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }
%>
<%
    String search = request.getParameter("search");
    readLogistics logisticsReader = new readLogistics();
    List<readLogistics.LogisticsRecord> rows = logisticsReader.fetchLogisticsSafe(search);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Logistics List (Simple)</title>
</head>
<body>
    <h1>Logistics List (Simple)</h1>

    <form method="get" action="logisticsRead.jsp">
        <label for="search">Search (plate/city/type/contact):</label><br>
        <input type="text" id="search" name="search" value="<%= esc(search) %>">
        <button type="submit">Filter</button>
    </form>

    <hr>
    <table border="1" cellpadding="6" cellspacing="0">
        <thead>
            <tr>
                <th>ID</th>
                <th>Plate</th>
                <th>City</th>
                <th>Region</th>
                <th>Vehicle Type</th>
                <th>Contact Person</th>
                <th>Contact Number</th>
                <th>Email</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
        <% if (rows.isEmpty()) { %>
            <tr><td colspan="9">No records found.</td></tr>
        <% } else {
               for (readLogistics.LogisticsRecord l : rows) { %>
            <tr>
                <td><%= l.getId() %></td>
                <td><%= esc(l.getLicensePlate()) %></td>
                <td><%= esc(l.getCity()) %></td>
                <td><%= esc(l.getRegion()) %></td>
                <td><%= esc(l.getVehicleType()) %></td>
                <td><%= esc(l.getContactPerson()) %></td>
                <td><%= esc(l.getContactNumber()) %></td>
                <td><%= esc(l.getEmail()) %></td>
                <td><%= l.getStatus() %></td>
            </tr>
        <%     }
           } %>
        </tbody>
    </table>
</body>
</html>
