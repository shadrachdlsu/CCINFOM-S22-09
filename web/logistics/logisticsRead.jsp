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
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Logistics Directory</title>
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
            align-items:center;
            gap:1rem;
            margin-bottom:1.2rem;
        }
        .back {
            width:42px;
            height:42px;
            border-radius:12px;
            background:var(--accent);
            color:#fff;
            display:inline-flex;
            align-items:center;
            justify-content:center;
            font-size:1.4rem;
            text-decoration:none;
            font-weight:700;
        }
        h1 { margin:0; }
        p.muted { margin:0.2rem 0 1rem; color:var(--muted); }
        form.search-bar {
            display:flex;
            gap:0.6rem;
            flex-wrap:wrap;
            align-items:center;
        }
        form.search-bar input {
            flex:1 1 250px;
            border-radius:999px;
            border:1px solid var(--border);
            padding:0.65rem 1.1rem;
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
            gap:0.6rem;
            flex-wrap:wrap;
        }
        .actions a {
            text-decoration:none;
            border:1px solid var(--border);
            border-radius:12px;
            padding:0.55rem 1rem;
            color:var(--text);
            background:#f8faff;
            font-weight:600;
        }
        .table-card {
            margin-top:1.4rem;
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
            padding:0.8rem 1rem;
            border-bottom:1px solid rgba(15, 23, 42, 0.06);
            text-align:left;
        }
        thead {
            background:#f8f9ff;
            text-transform:uppercase;
            letter-spacing:0.06em;
            font-size:0.8rem;
            color:var(--muted);
        }
        tbody tr:nth-child(odd) td { background:rgba(0,0,0,0.015); }
        .muted { color:var(--muted); }
    </style>
</head>
<body>
    <main>
        <header>
            <a class="back" href="logisticsLogin.html">&lt;</a>
            <div>
                <h1>Logistics directory</h1>
                <p class="muted">Browse carriers by plate, contact, or location.</p>
            </div>
        </header>

        <form class="search-bar" method="get" action="logisticsRead.jsp">
            <input type="search" id="search" name="search" value="<%= esc(search) %>" placeholder="Search plate, city, type, or contact">
            <button type="submit">Search</button>
        </form>

        <div class="actions">
            <a href="logisticsAdd.jsp">Add logistics</a>
            <a href="updateLogistics.jsp">Update logistics</a>
            <a href="logisticsWarehouse.jsp">Go to logistics workspace</a>
        </div>

        <div class="table-card">
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Plate</th>
                        <th>City</th>
                        <th>Region</th>
                        <th>Vehicle</th>
                        <th>Contact</th>
                        <th>Phone</th>
                        <th>Email</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% if (rows.isEmpty()) { %>
                    <tr><td colspan="9" class="muted">No records found.</td></tr>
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
        </div>
    </main>
</body>
</html>
