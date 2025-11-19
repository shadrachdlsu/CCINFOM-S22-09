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
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Storage Directory</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        :root {
            font-family: "Inter", "Segoe UI", system-ui, sans-serif;
            --bg: #f3f4f8;
            --card: #ffffff;
            --text: #0f172a;
            --muted: #6b7280;
            --accent: #2563eb;
            --border: rgba(15, 23, 42, 0.12);
        }
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            padding: 2.5rem 1rem;
            background: var(--bg);
            color: var(--text);
        }
        main {
            width: min(1100px, 100%);
            background: var(--card);
            border-radius: 20px;
            padding: 2.25rem;
            box-shadow: 0 25px 60px rgba(15, 23, 42, 0.12);
            border: 1px solid var(--border);
        }
        header {
            display:flex;
            flex-wrap:wrap;
            gap:1rem;
            align-items:center;
            justify-content:space-between;
        }
        .back {
            display:inline-flex;
            align-items:center;
            justify-content:center;
            width:42px;
            height:42px;
            border-radius:12px;
            background:var(--accent);
            color:#fff;
            text-decoration:none;
            font-weight:700;
            font-size:1.4rem;
        }
        h1 {
            margin:0;
            font-size:1.65rem;
            letter-spacing:-0.01em;
        }
        form.search-bar {
            display:flex;
            gap:0.6rem;
            align-items:center;
            margin-top:1.5rem;
            flex-wrap:wrap;
        }
        form.search-bar input {
            flex:1 1 260px;
            border-radius:999px;
            border:1px solid var(--border);
            padding:0.65rem 1.2rem;
            font-size:1rem;
        }
        form.search-bar button {
            border:none;
            border-radius:999px;
            padding:0.65rem 1.5rem;
            background:var(--accent);
            color:#fff;
            font-weight:600;
            cursor:pointer;
        }
        .actions {
            margin-top:1rem;
            display:flex;
            gap:0.5rem;
            flex-wrap:wrap;
        }
        .actions a {
            text-decoration:none;
            border:1px solid var(--border);
            border-radius:10px;
            padding:0.5rem 0.9rem;
            color:var(--text);
            font-weight:600;
            background:#f8fafc;
        }
        .table-card {
            margin-top:1.5rem;
            border:1px solid var(--border);
            border-radius:16px;
            overflow:hidden;
        }
        table {
            width:100%;
            border-collapse:collapse;
            font-size:0.95rem;
        }
        th, td {
            padding:0.85rem 1rem;
            border-bottom:1px solid rgba(15, 23, 42, 0.06);
            text-align:left;
        }
        thead {
            background:#f8f9ff;
            text-transform:uppercase;
            font-size:0.8rem;
            letter-spacing:0.08em;
            color:var(--muted);
        }
        tbody tr:nth-child(odd) td { background:rgba(0,0,0,0.015); }
        .muted { color: var(--muted); }
    </style>
</head>
<body>
    <main>
        <header>
            <div style="display:flex; align-items:center; gap:1rem;">
                <a class="back" href="storageLogin.html">&lt;</a>
                <div>
                    <h1>Storage directory</h1>
                    <p class="muted">Find storage partners by company, city, or contacts.</p>
                </div>
            </div>
        </header>

        <form class="search-bar" method="get" action="storageRead.jsp">
            <input type="search" id="search" name="search" value="<%= esc(search) %>" placeholder="Search company, city, or contact person">
            <button type="submit">Search</button>
        </form>

        <div class="actions">
            <a href="storageAdd.jsp">Add storage</a>
            <a href="updateStorage.jsp">Update storage</a>
            <a href="storageWarehouse.jsp">Go to warehouse portal</a>
        </div>

        <div class="table-card">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Company</th>
                        <th>City</th>
                        <th>Region</th>
                        <th>Contact</th>
                        <th>Phone</th>
                        <th>Email</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% if (rows.isEmpty()) { %>
                    <tr><td colspan="8" class="muted">No records found.</td></tr>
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
        </div>
    </main>
</body>
</html>
