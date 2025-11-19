<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, client.readClient" %>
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
    
    private String fallback(String value) {
        if (value == null) {
            return "—";
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? "—" : trimmed;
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

        return "—";
    }
%>
<%
    String search = request.getParameter("q");
    String trimmedSearch = (search != null) ? search.trim() : "";
    String errorMessage = null;
    List<readClient.ClientRecord> clientRows = new ArrayList<readClient.ClientRecord>();

    try {
        readClient helper = new readClient();
        clientRows = helper.fetchClients(trimmedSearch);
    } catch (Exception e) {
        errorMessage = e.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Clients | Read</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            :root {
                font-family: "Inter", "Segoe UI", system-ui, sans-serif;
                --bg: #f3f4f8;
                --card: #ffffff;
                --text: #1f2933;
                --muted: #6b7280;
                --accent: #3662ff;
                --border: rgba(15, 23, 42, 0.08);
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
                padding: 3rem 1.5rem;
                background: var(--bg);
                color: var(--text);
            }

            main {
                width: min(1100px, 100%);
                background: var(--card);
                border-radius: 22px;
                padding: 2.5rem;
                box-shadow: 0 25px 60px rgba(15, 23, 42, 0.12);
                border: 1px solid var(--border);
            }

            header {
                display: flex;
                flex-wrap: wrap;
                gap: 1rem;
                justify-content: space-between;
                align-items: center;
            }

            h1 {
                margin: 0;
                font-size: 1.75rem;
                letter-spacing: -0.02em;
            }

            form {
                display: flex;
                align-items: center;
                gap: 0.5rem;
            }

            input[type="search"] {
                border: 1px solid var(--border);
                border-radius: 999px;
                padding: 0.55rem 1rem;
                min-width: 240px;
                font-size: 0.95rem;
            }

            button {
                border: none;
                border-radius: 999px;
                padding: 0.55rem 1.3rem;
                font-weight: 600;
                background: var(--accent);
                color: #fff;
                cursor: pointer;
            }

            .table-card {
                margin-top: 2rem;
                border-radius: 18px;
                border: 1px solid var(--border);
                overflow: hidden;
            }

            table {
                width: 100%;
                border-collapse: collapse;
                font-size: 0.95rem;
            }

            thead {
                background: #f8f9ff;
            }

            th, td {
                padding: 0.95rem 1rem;
                text-align: left;
                border-bottom: 1px solid rgba(15, 23, 42, 0.05);
            }

            th {
                font-size: 0.85rem;
                text-transform: uppercase;
                letter-spacing: 0.05em;
                color: var(--muted);
            }

            tbody tr:hover {
                background: rgba(54, 98, 255, 0.04);
            }

            .muted {
                color: var(--muted);
                font-size: 0.9rem;
            }

            .error {
                margin-top: 1rem;
                padding: 0.75rem 1rem;
                border-radius: 10px;
                background: #fee2e2;
                color: #991b1b;
                border: 1px solid #fecaca;
            }

            @media (max-width: 768px) {
                main {
                    padding: 1.75rem;
                }

                header {
                    flex-direction: column;
                    align-items: flex-start;
                }

                form {
                    width: 100%;
                }

                input[type="search"] {
                    flex: 1;
                    min-width: unset;
                }

                button {
                    padding: 0.5rem 1rem;
                }

                table,
                thead {
                    display: block;
                }

                thead {
                    display: none;
                }

                tbody tr {
                    display: grid;
                    grid-template-columns: repeat(2, minmax(0, 1fr));
                    gap: 0.3rem 1rem;
                    padding: 1rem;
                    border-bottom: 1px solid rgba(15, 23, 42, 0.08);
                }

                td {
                    padding: 0;
                    border: none;
                    font-size: 0.9rem;
                }

                td::before {
                    content: attr(data-label);
                    display: block;
                    font-size: 0.75rem;
                    letter-spacing: 0.08em;
                    text-transform: uppercase;
                    color: var(--muted);
                    margin-bottom: 0.2rem;
                }
            }
        </style>
    </head>
    <body>
        <main>
            <header>
                <div>
                    <div class="actions" style="display:flex; align-items:center; gap:1rem; margin-bottom:1rem;">
                            <a class="back" href="clientAdminView.html"style="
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

                        <h1 style="margin:0;">Client Roster</h1>
                    </div>
                    
                    <p class="muted">Sorted list of every registered client with quick filtering.</p>
                </div>
                <form method="get" action="clientRead.jsp">
                    <input type="search" name="q" placeholder="Search by name, type, or city" value="<%= esc(trimmedSearch) %>">
                    <button type="submit">Search</button>
                </form>
            </header>

            <section class="table-card">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Type</th>
                            <th>Location</th>
                            <th>Contact</th>
                            <th>Email</th>
                            <th>Address</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            if (clientRows.isEmpty() && errorMessage == null) {
                        %>
                                <tr>
                                    <td colspan="7" class="muted">No clients found.</td>
                                </tr>
                        <%
                            } else {
                                for (readClient.ClientRecord record : clientRows) {
                                    String location = formatLocation(record.getCity(), record.getRegion());
                                    String contact = fallback(record.getContact());
                                    String email = fallback(record.getEmail());
                                    String address = fallback(record.getAddress());
                                    String name = fallback(record.getName());
                                    String type = fallback(record.getType());
                                    String statusFlag = String.valueOf(record.getStatus());
                        %>
                                    <tr>
                                        <td data-label="ID"><%= esc(String.valueOf(record.getId())) %></td>
                                        <td data-label="Name"><%= esc(name) %></td>
                                        <td data-label="Type"><%= esc(type) %></td>
                                        <td data-label="Location"><%= esc(location) %></td>
                                        <td data-label="Contact"><%= esc(contact) %></td>
                                        <td data-label="Email"><%= esc(email) %></td>
                                        <td data-label="Address"><%= esc(address) %></td>
                                        <td data-label="Status"><%= esc(statusFlag) %></td>
                                    </tr>
                        <%
                                }
                            }
                        %>
                    </tbody>
                </table>
            </section>

            <% if (errorMessage != null) { %>
                <p class="error">Error loading clients: <%= esc(errorMessage) %></p>
            <% } %>
        </main>
    </body>
</html>
