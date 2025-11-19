<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%!
    private String esc(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;");
    }

    private static class CheckoutItem {
        int inventoryId;
        int cropId;
        int farmerId;
        String cropName;
        String gradeName;
        String farmerName;
        int quantity;
        int requestedQuantity;
        int price;
        java.sql.Date depositedDate;
    }

    private static class OptionItem {
        int id;
        String name;

        OptionItem(int id, String name) {
            this.id = id;
            this.name = name;
        }
    }
%>
<%
    String[] selected = request.getParameterValues("inventoryId");
    String clientIdParam = request.getParameter("clientID");
    String deliveryAddress = request.getParameter("deliveryAddress");
    String deliveryCityParam = request.getParameter("deliveryCityID");
    String selectedRegionID = request.getParameter("deliveryRegionID");
    String remarks = request.getParameter("remarks");
    String paymentMethod = request.getParameter("paymentMethod");
    String cardType = request.getParameter("cardType");

    List<CheckoutItem> items = new ArrayList<>();
    List<OptionItem> regions = new ArrayList<>();
    List<OptionItem> cities = new ArrayList<>();
    String error = null;
    String regionLoadError = null;
    String cityLoadError = null;
    Integer clientId = null;
    Integer deliveryCityId = null;
    BigDecimal totalAmount = BigDecimal.ZERO;

    // Parse required numeric inputs
    try {
        clientId = Integer.parseInt(clientIdParam != null ? clientIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Client ID is missing or invalid.";
    }

    // Parse optional delivery city for now; we only require it when inserting
    if (deliveryCityParam != null && !deliveryCityParam.trim().isEmpty()) {
        try {
            deliveryCityId = Integer.parseInt(deliveryCityParam.trim());
        } catch (NumberFormatException ex) {
            error = "Delivery city ID must be numeric.";
        }
    }

    boolean hasPaymentMethod = paymentMethod != null && !paymentMethod.trim().isEmpty();
    boolean cardSelected = "CARD".equalsIgnoreCase(paymentMethod);
    boolean cardReady = !cardSelected || (cardType != null && !cardType.trim().isEmpty());
    boolean readyForInsert = (deliveryAddress != null && !deliveryAddress.trim().isEmpty() && deliveryCityId != null && hasPaymentMethod && cardReady);

    if (error == null && (selected == null || selected.length == 0)) {
        error = "No crops selected for checkout.";
    }

    if (error == null) {
        List<Integer> ids = new ArrayList<>();
        try {
            for (String idStr : selected) {
                ids.add(Integer.parseInt(idStr));
            }
        } catch (NumberFormatException ex) {
            error = "Invalid selection.";
        }

        if (error == null) {
            String placeholders = String.join(",", Collections.nCopies(ids.size(), "?"));
            String sql = "SELECT ci.inventoryID, ci.cropID, ci.farmerID, ci.stockQuantity, ci.price, ci.depositedDate, "
                       + "cr.cropName, cg.gradeName, f.name AS farmerName "
                       + "FROM cropinventory ci "
                       + "INNER JOIN crops cr ON ci.cropID = cr.cropID "
                       + "LEFT JOIN cropgrades cg ON ci.cropGrade = cg.gradeID "
                       + "LEFT JOIN farmers f ON ci.farmerID = f.farmerID "
                       + "WHERE ci.inventoryID IN (" + placeholders + ")";

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                try (Connection conn = DriverManager.getConnection(
                         "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                         "root",
                         "p@ssword");
                     PreparedStatement ps = conn.prepareStatement(sql)) {
                    int idx = 1;
                    for (Integer id : ids) {
                        ps.setInt(idx++, id);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            CheckoutItem item = new CheckoutItem();
                            item.inventoryId = rs.getInt("inventoryID");
                            item.cropId = rs.getInt("cropID");
                            item.farmerId = rs.getInt("farmerID");
                            item.cropName = rs.getString("cropName");
                            item.gradeName = rs.getString("gradeName");
                            item.farmerName = rs.getString("farmerName");
                            item.quantity = rs.getInt("stockQuantity");
                            item.price = rs.getInt("price");
                            item.depositedDate = rs.getDate("depositedDate");

                            String qtyParam = request.getParameter("quantity_" + item.inventoryId);
                            int requested = 1;
                            try {
                                requested = Integer.parseInt(qtyParam != null ? qtyParam.trim() : "1");
                            } catch (NumberFormatException ex) {
                                requested = 1;
                            }
                            if (requested <= 0) {
                                error = "Requested quantity must be at least 1.";
                                break;
                            }
                            if (requested > item.quantity) {
                                error = "Requested quantity for " + item.cropName + " exceeds stock (" + item.quantity + ").";
                                break;
                            }
                            item.requestedQuantity = requested;
                            items.add(item);
                            totalAmount = totalAmount.add(BigDecimal.valueOf((long) item.price * item.requestedQuantity));
                        }
                    }
                }
            } catch (Exception ex) {
                error = ex.getMessage();
            }
        }
    }

    // Load regions and cities for dropdowns
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(
                 "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                 "root",
                 "p@ssword")) {

            try (PreparedStatement ps = conn.prepareStatement("SELECT regionID, regionName FROM Region ORDER BY regionName");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    regions.add(new OptionItem(rs.getInt("regionID"), rs.getString("regionName")));
                }
            }

            PreparedStatement cityPs;
            if (selectedRegionID != null && !selectedRegionID.trim().isEmpty()) {
                cityPs = conn.prepareStatement("SELECT cityID, cityName FROM City WHERE regionID = ? ORDER BY cityName");
                cityPs.setInt(1, Integer.parseInt(selectedRegionID.trim()));
            } else {
                cityPs = conn.prepareStatement("SELECT cityID, cityName FROM City ORDER BY cityName");
            }

            try (ResultSet rs = cityPs.executeQuery()) {
                while (rs.next()) {
                    cities.add(new OptionItem(rs.getInt("cityID"), rs.getString("cityName")));
                }
            }
            cityPs.close();
        }
    } catch (Exception ex) {
        regionLoadError = cityLoadError = ex.getMessage();
    }
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Client Checkout</title>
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

            .table {
                width: 100%;
                border-collapse: collapse;
                border-spacing: 0;
                background: var(--surface);
                border-radius: 12px;
                overflow: hidden;
                border: 1px solid var(--border);
            }

            .table th,
            .table td {
                padding: 0.75rem 0.85rem;
                text-align: left;
                font-size: 0.97rem;
            }

            .table th {
                background: rgba(0, 0, 0, 0.03);
                font-weight: 700;
                letter-spacing: -0.01em;
            }

            .table tbody tr:nth-child(odd) td {
                background: rgba(0, 0, 0, 0.02);
            }

            .back {
                display: inline-flex;
                margin-top: 1.2rem;
                text-decoration: none;
                font-weight: 600;
                color: var(--accent);
            }
        </style>
    </head>
    <body>
        <main>
            
            <%
                String backHref = "clientView.jsp" + (clientId != null ? "?clientID=" + clientId : "");
            %>
            
            <div class="actions" style="display:flex; align-items:center; gap:1rem; margin-bottom:1rem;">
                    <a class="back" href="<%= backHref %>"style="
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

                <h1 style="margin:0;">Client Checkout</h1>
            </div>
                        
            <p>Review the crops you selected.</p>

            <% if (error != null) { %>
                <p style="color:#b91c1c;font-weight:600;">Error: <%= esc(error) %></p>
            <% } else if (selected == null || selected.length == 0) { %>
                <p class="muted">No items were selected. Please go back and pick crops to checkout.</p>
            <% } else if (items.isEmpty()) { %>
                <p class="muted">Selected items could not be loaded. They may be unavailable.</p>
            <% } else { %>
                <% if (!readyForInsert) { %>
                    <p class="muted">Add delivery and payment details to place the order.</p>
                    <form method="post" action="ClientCheckout.jsp" style="display:grid; gap:0.85rem;">
                        <input type="hidden" name="clientID" value="<%= clientId %>">
                        <% for (CheckoutItem item : items) { %>
                            <input type="hidden" name="inventoryId" value="<%= item.inventoryId %>">
                            <input type="hidden" name="quantity_<%= item.inventoryId %>" value="<%= item.requestedQuantity %>">
                        <% } %>
                        <label>
                            Region
                            <select name="deliveryRegionID" onchange="this.form.submit()" style="width:100%;padding:0.65rem;border-radius:10px;border:1px solid var(--border);">
                                <option value="">-- Select region --</option>
                                <% if (regionLoadError != null) { %>
                                    <option disabled><%= esc(regionLoadError) %></option>
                                <% } else { 
                                       for (OptionItem r : regions) {
                                           boolean sel = selectedRegionID != null && selectedRegionID.equals(String.valueOf(r.id));
                                %>
                                    <option value="<%= r.id %>" <%= sel ? "selected" : "" %>><%= esc(r.name) %></option>
                                <%     } 
                                   } %>
                            </select>
                        </label>
                        <label>
                            City
                            <select name="deliveryCityID" required style="width:100%;padding:0.65rem;border-radius:10px;border:1px solid var(--border);">
                                <option value="">-- Select city --</option>
                                <% if (cityLoadError != null) { %>
                                    <option disabled><%= esc(cityLoadError) %></option>
                                <% } else {
                                       for (OptionItem c : cities) {
                                           boolean sel = (deliveryCityId != null && deliveryCityId == c.id);
                                %>
                                    <option value="<%= c.id %>" <%= sel ? "selected" : "" %>><%= esc(c.name) %></option>
                                <%     }
                                   } %>
                            </select>
                        </label>
                        <label>
                            Delivery address
                            <input type="text" name="deliveryAddress" value="<%= deliveryAddress != null ? esc(deliveryAddress) : "" %>" required placeholder="House number, street, city" style="width:100%;padding:0.65rem;border-radius:10px;border:1px solid var(--border);">
                        </label>
                        <fieldset style="border:1px solid var(--border);border-radius:10px;padding:0.75rem;">
                            <legend style="padding:0 6px;color:var(--muted);">Payment method</legend>
                            <label style="display:block;margin-bottom:0.4rem;">
                                <input type="radio" name="paymentMethod" value="COD" <%= "COD".equalsIgnoreCase(paymentMethod) ? "checked" : "" %> required>
                                Cash on Delivery (COD)
                            </label>
                            <label style="display:block;margin-bottom:0.4rem;">
                                <input type="radio" name="paymentMethod" value="CARD" <%= "CARD".equalsIgnoreCase(paymentMethod) ? "checked" : "" %>>
                                Card
                            </label>
                            <label style="display:block;margin-left:1.5rem;margin-top:0.35rem;">
                                Card type (e.g., Visa, MasterCard)
                                <input type="text" name="cardType" value="<%= cardType != null ? esc(cardType) : "" %>" placeholder="Visa" style="width:60%;padding:0.5rem;border-radius:8px;border:1px solid var(--border);" <%= "CARD".equalsIgnoreCase(paymentMethod) ? "required" : "" %>>
                            </label>
                        </fieldset>
                        <label>
                            Remarks
                            <textarea name="remarks" rows="3" placeholder="Optional notes" style="width:100%;padding:0.65rem;border-radius:10px;border:1px solid var(--border);"><%= remarks != null ? esc(remarks) : "" %></textarea>
                        </label>
                        <table class="table" style="margin-top:1rem;">
                            <thead>
                                <tr>
                                    <th>Crop</th>
                                    <th>Grade</th>
                                    <th>Farmer</th>
                                    <th>Available</th>
                                    <th>Requested</th>
                                    <th>Price</th>
                                    <th>Deposited</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (CheckoutItem item : items) { %>
                                    <tr>
                                        <td><%= esc(item.cropName) %></td>
                                        <td><%= esc(item.gradeName != null ? item.gradeName : "N/A") %></td>
                                        <td><%= esc(item.farmerName != null ? item.farmerName : "N/A") %></td>
                                        <td><%= item.quantity %></td>
                                        <td><%= item.requestedQuantity %></td>
                                        <td>PHP <%= item.price %></td>
                                        <td><%= item.depositedDate != null ? esc(item.depositedDate.toString()) : "Not set" %></td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                        <p class="total">Order total: PHP <%= totalAmount %></p>
                        <button type="submit" style="padding:0.75rem 1.2rem;border:none;border-radius:10px;background:#16a34a;color:#fff;font-weight:700;cursor:pointer;">Place order</button>
                    </form>
                <% } else { %>
                    <%
                        Long orderId = null;
                        Connection conn = null;
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            conn = DriverManager.getConnection(
                                "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC",
                                "root",
                                "p@ssword");
                            conn.setAutoCommit(false);

                            String insertSql = "INSERT INTO orders (clientID, logisticID, orderDate, statusID, remarks, deliveryAddress, deliveryCityID) "
                                             + "VALUES (?, NULL, NOW(), 1, ?, ?, ?)";
                            try (PreparedStatement insertPs = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                                insertPs.setInt(1, clientId);
                                insertPs.setString(2, remarks != null ? remarks.trim() : null);
                                insertPs.setString(3, deliveryAddress != null ? deliveryAddress.trim() : null);
                                insertPs.setInt(4, deliveryCityId);
                                insertPs.executeUpdate();
                                try (ResultSet keys = insertPs.getGeneratedKeys()) {
                                    if (keys.next()) {
                                        orderId = keys.getLong(1);
                                    }
                                }
                            }

                            if (orderId == null) {
                                throw new Exception("Failed to create order.");
                            }

                            String detailSql = "INSERT INTO orderdetails (orderID, cropID, orderQuantity, orderPrice, farmerID, farmerAmount, farmerPaid) "
                                              + "VALUES (?, ?, ?, ?, ?, ?, 'NO')";
                            String updateStockSql = "UPDATE cropinventory SET stockQuantity = stockQuantity - ? "
                                                   + "WHERE inventoryID = ? AND stockQuantity >= ?";
                            String paymentSql = "INSERT INTO payments (orderID, paymentMethod, paymentAmount, paymentStatus, paymentDate) "
                                               + "VALUES (?, ?, ?, ?, NOW())";

                            try (PreparedStatement detailPs = conn.prepareStatement(detailSql);
                                 PreparedStatement stockPs = conn.prepareStatement(updateStockSql);
                                 PreparedStatement paymentPs = conn.prepareStatement(paymentSql)) {
                                for (CheckoutItem item : items) {
                                    detailPs.setLong(1, orderId);
                                    detailPs.setInt(2, item.cropId);
                                    detailPs.setInt(3, item.requestedQuantity);
                                    detailPs.setInt(4, item.price);
                                    detailPs.setInt(5, item.farmerId);
                                    BigDecimal farmerAmount = BigDecimal.valueOf((long) item.price * item.requestedQuantity);
                                    detailPs.setBigDecimal(6, farmerAmount);
                                    detailPs.executeUpdate();

                                    stockPs.setInt(1, item.requestedQuantity);
                                    stockPs.setInt(2, item.inventoryId);
                                    stockPs.setInt(3, item.requestedQuantity);
                                    int updated = stockPs.executeUpdate();
                                    if (updated == 0) {
                                        throw new Exception("Insufficient stock to fulfill " + item.cropName);
                                    }
                                }

                                String methodLabel = "COD".equalsIgnoreCase(paymentMethod) ? "COD" : (cardType != null && !cardType.trim().isEmpty() ? cardType.trim() : "Card");
                                String statusLabel = "COD".equalsIgnoreCase(paymentMethod) ? "unpaid" : "paid";
                                paymentPs.setLong(1, orderId);
                                paymentPs.setString(2, methodLabel);
                                paymentPs.setBigDecimal(3, totalAmount);
                                paymentPs.setString(4, statusLabel);
                                paymentPs.executeUpdate();
                            }

                            conn.commit();
                        } catch (Exception ex) {
                            if (conn != null) {
                                try { conn.rollback(); } catch (Exception ignore) {}
                            }
                            error = ex.getMessage();
                        } finally {
                            if (conn != null) {
                                try { conn.setAutoCommit(true); conn.close(); } catch (Exception ignore) {}
                            }
                        }
                    %>

                    <% if (error != null) { %>
                        <p style="color:#b91c1c;font-weight:600;">Error creating order: <%= esc(error) %></p>
                    <% } else { %>
                        <p style="color:#15803d;font-weight:600;">Order created successfully. Order ID: <%= orderId != null ? orderId : "N/A" %></p>
                        <p class="muted">Client ID: <%= clientId %> | Delivery City ID: <%= deliveryCityId %> | Address: <%= esc(deliveryAddress) %></p>
                        <p><a href="clientReceipt.jsp?orderID=<%= orderId %>&clientID=<%= clientId %>">View receipt</a></p>
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>Crop</th>
                                    <th>Grade</th>
                                    <th>Farmer</th>
                                    <th>Available</th>
                                    <th>Requested</th>
                                    <th>Price</th>
                                    <th>Deposited</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (CheckoutItem item : items) { %>
                                    <tr>
                                        <td><%= esc(item.cropName) %></td>
                                        <td><%= esc(item.gradeName != null ? item.gradeName : "N/A") %></td>
                                        <td><%= esc(item.farmerName != null ? item.farmerName : "N/A") %></td>
                                        <td><%= item.quantity %></td>
                                        <td><%= item.requestedQuantity %></td>
                                        <td>PHP <%= item.price %></td>
                                    <td><%= item.depositedDate != null ? esc(item.depositedDate.toString()) : "Not set" %></td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                        <p class="total">Order total: PHP <%= totalAmount %></p>
                    <% } %>
                <% } %>
            <% } %>

            <!--
            <%
                //String backHref = "clientView.jsp" + (clientId != null ? "?clientID=" + clientId : "");
            %>
            <a class="back" href="<%= backHref %>">Back to crops</a>
            -->
            
        </main>
    </body>
</html>
