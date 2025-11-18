<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="storage.readStorage" %>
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
    readStorage storageReader = new readStorage();
    List<readStorage.StorageRecord> rows = storageReader.fetchStorageSafe(search);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Storage List (Simple)</title>
</head>
<body>
    <h1>Storage List (Simple)</h1>

    <form method="get" action="storageRead.jsp">
        <label for="search">Search (company/city/contact):</label><br>
        <input type="text" id="search" name="search" value="<%= esc(search) %>">
        <button type="submit">Filter</button>
    </form>

    <hr>
    <table border="1" cellpadding="6" cellspacing="0">
        <thead>
            <tr>
                <th>ID</th>
                <th>Company</th>
                <th>City</th>
                <th>Region</th>
                <th>Contact Person</th>
                <th>Contact Number</th>
                <th>Email</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
        <% if (rows.isEmpty()) { %>
            <tr><td colspan="8">No records found.</td></tr>
        <% } else {
               for (readStorage.StorageRecord s : rows) { %>
            <tr>
                <td><%= s.getId() %></td>
                <td><%= esc(s.getCompanyName()) %></td>
                <td><%= esc(s.getCity()) %></td>
                <td><%= esc(s.getRegion()) %></td>
                <td><%= esc(s.getContactPerson()) %></td>
                <td><%= esc(s.getContactNumber()) %></td>
                <td><%= esc(s.getEmail()) %></td>
                <td><%= s.getStatus() %></td>
            </tr>
        <%     }
           } %>
        </tbody>
    </table>
</body>
</html>
