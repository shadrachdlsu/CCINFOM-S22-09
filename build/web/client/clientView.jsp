<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%!
    private String esc(String value) {
        if (value == null) {
            return "";
        }
        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;");
    }

    private String jsonEsc(String value) {
        if (value == null) {
            return "";
        }
        return value
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\r", " ")
            .replace("\n", " ");
    }

    private static class InventoryItem {
        int inventoryId;
        String cropName;
        String gradeName;
        String farmerName;
        int quantity;
        int price;
        java.sql.Date depositedDate;
    }
%>
<% 
    String clientIdParam = request.getParameter("clientID");
    Integer clientId = null;
    String clientName = null;
    String clientError = null;

    try {
        clientId = Integer.parseInt(clientIdParam != null ? clientIdParam.trim() : "");
        Class.forName("com.mysql.cj.jdbc.Driver");
        String clientSql = "SELECT name, status FROM Clients WHERE clientID = ?";
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword");
             PreparedStatement ps = conn.prepareStatement(clientSql)) {
            ps.setInt(1, clientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int status = rs.getInt("status");
                    if (status == 1) {
                        clientName = rs.getString("name");
                    } else {
                        clientError = "Client is inactive.";
                    }
                } else {
                    clientError = "Client not found.";
                }
            }
        }
    } catch (NumberFormatException ex) {
        clientError = "Client ID must be numeric.";
    } catch (Exception ex) {
        clientError = ex.getMessage();
    }

    List<InventoryItem> inventoryItems = new ArrayList<>();
    String error = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String inventorySql = "SELECT ci.inventoryID, ci.stockQuantity, ci.price, ci.depositedDate, "
                            + "cr.cropName, cg.gradeName, f.name AS farmerName "
                            + "FROM cropinventory ci "
                            + "INNER JOIN crops cr ON ci.cropID = cr.cropID "
                            + "LEFT JOIN cropgrades cg ON ci.cropGrade = cg.gradeID "
                            + "LEFT JOIN farmers f ON ci.farmerID = f.farmerID "
                            + "WHERE ci.stockQuantity > 0 "
                            + "ORDER BY cr.cropName, cg.gradeName, ci.depositedDate DESC";

        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword");
             PreparedStatement invPs = conn.prepareStatement(inventorySql);
             ResultSet invRs = invPs.executeQuery()) {

            while (invRs.next()) {
                InventoryItem item = new InventoryItem();
                item.inventoryId = invRs.getInt("inventoryID");
                item.cropName = invRs.getString("cropName");
                item.gradeName = invRs.getString("gradeName");
                item.farmerName = invRs.getString("farmerName");
                item.quantity = invRs.getInt("stockQuantity");
                item.price = invRs.getInt("price");
                item.depositedDate = invRs.getDate("depositedDate");
                inventoryItems.add(item);
            }
        }
    } catch (Exception ex) {
        error = ex.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Client Crop View</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            :root {
                font-family: "Segoe UI", system-ui, -apple-system, BlinkMacSystemFont, sans-serif;
                color-scheme: light dark;
                --surface: rgba(255, 255, 255, 0.95);
                --text: #0b1324;
                --muted: #6b7280;
                --accent: #2563eb;
                --border: rgba(15, 23, 42, 0.1);
            }

            @media (prefers-color-scheme: dark) {
                :root {
                    --surface: rgba(17, 24, 39, 0.9);
                    --text: #e5e7eb;
                    --muted: #9ca3af;
                    --border: rgba(255, 255, 255, 0.12);
                }
            }

            * { box-sizing: border-box; }

            body {
                margin: 0;
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 2rem;
                background: radial-gradient(circle at top, #eef2ff, #f8fafc);
                color: var(--text);
            }

            main {
                width: min(720px, 100%);
                background: var(--surface);
                border-radius: 20px;
                padding: 2.4rem 2rem;
                box-shadow: 0 25px 60px rgba(15, 23, 42, 0.15);
                border: 1px solid var(--border);
            }

            h1 { margin: 0; font-size: 1.7rem; letter-spacing: -0.02em; }
            p { color: var(--muted); margin: 0.8rem 0 1.6rem; }

            .inventory-table {
                width: 100%;
                border-collapse: collapse;
                border-spacing: 0;
                background: var(--surface);
                border-radius: 12px;
                overflow: hidden;
                border: 1px solid var(--border);
            }

            .inventory-table th,
            .inventory-table td {
                padding: 0.75rem 0.85rem;
                text-align: left;
                font-size: 0.97rem;
            }

            .inventory-table th {
                background: rgba(0, 0, 0, 0.03);
                font-weight: 700;
                letter-spacing: -0.01em;
            }

            .inventory-table tbody tr:nth-child(odd) td {
                background: rgba(0, 0, 0, 0.02);
            }

            .link-button {
                display: inline-flex;
                align-items: center;
                justify-content: center;
                gap: 0.5rem;
                padding: 0.65rem 1.25rem;
                border-radius: 999px;
                border: 1px solid var(--border);
                background: var(--accent);
                color: #fff;
                font-weight: 600;
                text-decoration: none;
                box-shadow: 0 12px 24px rgba(37, 99, 235, 0.18);
                transition: transform 150ms ease;
            }

            .link-button:active { transform: translateY(1px); }
        </style>
    </head>
    <body>
        <main>
            
            <div style="display:flex; align-items:center; gap:1rem; margin-bottom:1rem;">
                <a href="clientLogin.html" style="
                    display:inline-block;
                    padding:0.6rem 1rem;
                    border:none;
                    border-radius:8px;
                    background:var(--accent);
                    color:#fff;
                    font-weight:700;
                    font-size:1.4rem;
                    cursor:pointer;
                    text-decoration:none;
                ">&lt;</a>

                <h1 style="margin:0;">Available Crops</h1>
            </div>
            
            <p style="display:flex;align-items:center;gap:0.75rem;flex-wrap:wrap;">
                <% if (clientName != null) { %>
                    <span>Welcome, <strong><%= esc(clientName) %></strong> (ID: <%= clientId %>)</span>
                <% } else if (clientError != null) { %>
                    <span style="color:#b91c1c;font-weight:600;"><%= esc(clientError) %></span>
                <% } else { %>
                    <span>Welcome, client.</span>
                <% } %>
                <%
                String selfRef = "clientViewSelf.jsp" + (clientId != null ? "?clientID=" + clientId : "");
                %>
                <a class="link-button" href=<%= selfRef %>>Profile view</a>
            </p>

            <% if (error != null) { %>
                <p style="color:#b91c1c;font-weight:600;">Error loading inventory: <%= esc(error) %></p>
            <% } else if (inventoryItems.isEmpty()) { %>
                <p class="muted">No crops are currently available with positive stock.</p>
            <% } else { %>
                <form method="post" action="ClientCheckout.jsp">
                    <input type="hidden" name="clientID" value="<%= clientId != null ? clientId : "" %>">
                    <table class="inventory-table">
                        <thead>
                            <tr>
                                <th style="width:5%;">Select</th>
                                <th>Crop</th>
                                <th>Grade</th>
                                <th>Farmer</th>
                                <th>Available</th>
                                <th>Request qty</th>
                                <th>Price</th>
                                <th>Deposited</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (InventoryItem item : inventoryItems) { %>
                                <tr>
                                    <td><input type="checkbox" name="inventoryId" value="<%= item.inventoryId %>"></td>
                                    <td><%= esc(item.cropName) %></td>
                                    <td><%= esc(item.gradeName != null ? item.gradeName : "N/A") %></td>
                                    <td><%= esc(item.farmerName != null ? item.farmerName : "N/A") %></td>
                                    <td><%= item.quantity %></td>
                                    <td>
                                        <input type="number"
                                               name="quantity_<%= item.inventoryId %>"
                                               value="1"
                                               min="1"
                                               max="<%= item.quantity %>"
                                               style="width:80px;padding:0.25rem 0.4rem;border-radius:8px;border:1px solid var(--border);">
                                    </td>
                                    <td>PHP <%= item.price %></td>
                                    <td><%= item.depositedDate != null ? esc(item.depositedDate.toString()) : "Not set" %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                    <div style="margin-top:1rem; display:flex; gap:0.75rem; flex-wrap:wrap;">
                        <button type="submit" class="link-button" style="background:#16a34a;">Checkout selected</button>
                    </div>
                </form>
            <% } %>
        </main>
    </body>
</html>
