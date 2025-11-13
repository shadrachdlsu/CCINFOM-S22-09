<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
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

    private String formatLocation(String city, String region) {
        String safeCity = (city == null) ? "" : city.trim();
        String safeRegion = (region == null) ? "" : region.trim();

        if (!safeCity.isEmpty() && !safeRegion.isEmpty()) {
            return safeCity + ", " + safeRegion;
        }
        if (!safeCity.isEmpty()) {
            return safeCity;
        }
        if (!safeRegion.isEmpty()) {
            return safeRegion;
        }
        return "Not set";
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
%>
<%
    String clientIdParam = request.getParameter("clientID");
    String mode = request.getParameter("mode");
    String trimmedClientId = (clientIdParam != null) ? clientIdParam.trim() : "";
    boolean hasClientIdInput = !trimmedClientId.isEmpty();
    Integer clientId = null;
    String error = null;
    boolean hasRecord = false;

    String name = null;
    String type = null;
    String contact = null;
    String email = null;
    String address = null;
    String location = null;
    boolean active = false;
    String activeLabel = "Inactive";

    if (hasClientIdInput) {
        try {
            clientId = Integer.parseInt(trimmedClientId);
        } catch (NumberFormatException ex) {
            error = "Client ID must be numeric.";
        }
    }

    if (error == null && clientId != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String sql = "SELECT c.clientID, c.name, c.contactNumber, c.email, c.address, c.isActive, "
                       + "ct.clientTypeName, ci.cityName, r.regionName "
                       + "FROM Clients c "
                       + "INNER JOIN ClientTypes ct ON c.clientTypeID = ct.clientTypeID "
                       + "INNER JOIN City ci ON c.cityID = ci.cityID "
                       + "LEFT JOIN Region r ON ci.regionID = r.regionID "
                       + "WHERE c.clientID = ?";

            try (Connection conn = DriverManager.getConnection(
                     "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                     "root",
                     "p@ssword");
                 PreparedStatement ps = conn.prepareStatement(sql)) {

                ps.setInt(1, clientId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        hasRecord = true;
                        name = rs.getString("name");
                        type = rs.getString("clientTypeName");
                        contact = rs.getString("contactNumber");
                        email = rs.getString("email");
                        address = rs.getString("address");
                        location = formatLocation(rs.getString("cityName"), rs.getString("regionName"));
                        active = rs.getInt("isActive") == 1;
                        activeLabel = active ? "Active" : "Inactive";
                    } else {
                        error = "Client not found.";
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    boolean validateOnly = "validate".equalsIgnoreCase(mode);
    if (validateOnly && !hasClientIdInput) {
        error = "Client ID is required.";
    }
    if (validateOnly) {
        response.setContentType("application/json");
        if (hasRecord) {
            out.print("{\"valid\":true}");
        } else {
            String jsonError = jsonEsc(error != null ? error : "Client ID is invalid.");
            out.print("{\"valid\":false,\"error\":\"" + jsonError + "\"}");
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Client View</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            :root {
                font-family: "Inter", "Segoe UI", system-ui, sans-serif;
                color-scheme: light dark;
                --surface: rgba(255, 255, 255, 0.9);
                --text: #111827;
                --muted: #6b7280;
                --accent: #2563eb;
                --border: rgba(15, 23, 42, 0.08);
            }

            @media (prefers-color-scheme: dark) {
                :root {
                    --surface: rgba(17, 24, 39, 0.92);
                    --text: #f3f4f6;
                    --muted: #9ca3af;
                    --border: rgba(255, 255, 255, 0.1);
                }
            }

            * {
                box-sizing: border-box;
            }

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
                width: min(560px, 100%);
                background: var(--surface);
                border-radius: 22px;
                padding: 2.5rem;
                box-shadow: 0 25px 60px rgba(15, 23, 42, 0.15);
                border: 1px solid var(--border);
            }

            h1 {
                margin: 0;
                font-size: 1.7rem;
                letter-spacing: -0.02em;
            }

            .muted {
                color: var(--muted);
                margin-top: 0.35rem;
            }

            form.lookup {
                margin-top: 1.5rem;
                display: flex;
                gap: 0.75rem;
                align-items: flex-end;
                flex-wrap: wrap;
            }

            form.lookup label {
                width: 100%;
                font-weight: 600;
                margin-bottom: 0.3rem;
            }

            form.lookup input {
                flex: 1;
                min-width: 160px;
                border-radius: 12px;
                border: 1px solid var(--border);
                padding: 0.6rem 0.8rem;
                font-size: 1rem;
            }

            form.lookup button {
                border: none;
                border-radius: 999px;
                background: var(--accent);
                color: #fff;
                padding: 0.65rem 1.4rem;
                font-weight: 600;
                cursor: pointer;
                box-shadow: 0 12px 24px rgba(37, 99, 235, 0.18);
            }

            .record-card {
                margin-top: 2rem;
                padding: 1.5rem;
                border-radius: 18px;
                border: 1px solid var(--border);
                background: rgba(37, 99, 235, 0.04);
            }

            dl {
                display: grid;
                grid-template-columns: 140px 1fr;
                gap: 0.65rem 1.25rem;
                margin: 0;
            }

            dt {
                font-weight: 600;
                color: var(--muted);
            }

            dd {
                margin: 0;
            }

            .status {
                display: inline-flex;
                align-items: center;
                gap: 0.4rem;
                padding: 0.25rem 0.85rem;
                border-radius: 999px;
                font-size: 0.9rem;
                font-weight: 600;
                background: rgba(34, 197, 94, 0.15);
                color: #15803d;
            }

            .status.inactive {
                background: rgba(248, 113, 113, 0.15);
                color: #b91c1c;
            }

            .error-card, .hint-card {
                margin-top: 2rem;
                padding: 1.2rem 1.4rem;
                border-radius: 12px;
            }

            .error-card {
                background: rgba(248, 113, 113, 0.18);
                border: 1px solid rgba(248, 113, 113, 0.3);
                color: #7f1d1d;
            }

            .hint-card {
                background: rgba(37, 99, 235, 0.08);
                border: 1px solid rgba(37, 99, 235, 0.18);
                color: var(--text);
            }

            .back-link {
                display: inline-flex;
                margin-top: 1.4rem;
                text-decoration: none;
                font-weight: 600;
                color: var(--accent);
            }

            @media (max-width: 640px) {
                body {
                    padding: 1.5rem;
                }

                main {
                    padding: 2rem 1.75rem;
                }

                dl {
                    grid-template-columns: 1fr;
                    gap: 0.25rem;
                }

                dt {
                    color: var(--text);
                    opacity: 0.8;
                }
            }
        </style>
    </head>
    <body>
        <main>
            <h1>Client portal</h1>
            <p class="muted">Enter a client ID below to load that record.</p>

            <form class="lookup" method="get" action="clientView.jsp">
                <label for="clientID">Client ID</label>
                <input type="number" id="clientID" name="clientID" placeholder="e.g. 1023"
                       value="<%= esc(trimmedClientId) %>">
                <button type="submit">Load client</button>
            </form>

            <% if (hasRecord) { %>
                <section class="record-card">
                    <dl>
                        <dt>Client ID</dt>
                        <dd><%= esc(String.valueOf(clientId)) %></dd>

                        <dt>Name</dt>
                        <dd><%= esc(name) %></dd>

                        <dt>Type</dt>
                        <dd><%= esc(type) %></dd>

                        <dt>isActive flag</dt>
                        <dd>
                            <span class="status <%= active ? "" : "inactive" %>">
                                <%= esc(activeLabel) %>
                            </span>
                        </dd>

                        <dt>Location</dt>
                        <dd><%= esc(location) %></dd>

                        <dt>Contact</dt>
                        <dd><%= esc(contact != null && !contact.trim().isEmpty() ? contact : "Not set") %></dd>

                        <dt>Email</dt>
                        <dd><%= esc(email != null && !email.trim().isEmpty() ? email : "Not set") %></dd>

                        <dt>Address</dt>
                        <dd><%= esc(address != null && !address.trim().isEmpty() ? address : "Not set") %></dd>
                    </dl>
                </section>
            <% } else if (hasClientIdInput) { %>
                <div class="error-card">
                    <strong>Unable to show client.</strong>
                    <p><%= esc(error != null ? error : "Client not found.") %></p>
                </div>
                <a href="clientLogin.html" class="back-link">Back to login</a>
            <% } else { %>
                <div class="hint-card">
                    <strong>No client selected.</strong>
                    <p>Provide a client ID above to see their latest record.</p>
                </div>
            <% } %>
        </main>
    </body>
</html>
