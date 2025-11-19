<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="logistics.LogisticsService" %>
<%@ page import="logistics.LogisticsService.OrderRow" %>
<%@ page import="logistics.LogisticsService.WarehouseStop" %>
<%@ page import="logistics.LogisticsService.LoadResult" %>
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
    String logisticIdParam = request.getParameter("logisticID");
    Integer logisticId = null;
    String error = null;

    try {
        logisticId = Integer.parseInt(logisticIdParam != null ? logisticIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Logistics ID is required.";
    }

    List<OrderRow> unclaimed = new ArrayList<>();
    List<OrderRow> myOrders = new ArrayList<>();
    Map<Integer, String> statusMap = new LinkedHashMap<>();
    Map<Long, List<WarehouseStop>> warehousesByOrder = new HashMap<>();
    Integer maxCapacity = null;
    int currentLoad = 0;
    String vehicleTypeName = null;

    if (error == null && "POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String orderIdParam = request.getParameter("orderID");
        try {
            LogisticsService svc = new LogisticsService();
            if ("claim".equals(action)) {
                long oid = Long.parseLong(orderIdParam);
                error = svc.claimOrder(logisticId, oid);
            } else if ("status".equals(action)) {
                long oid = Long.parseLong(orderIdParam);
                int statusId = Integer.parseInt(request.getParameter("statusID"));
                error = svc.updateStatus(logisticId, oid, statusId);
            } else if ("payment".equals(action)) {
                long oid = Long.parseLong(orderIdParam);
                String paymentStatus = request.getParameter("paymentStatus");
                String method = request.getParameter("paymentMethod");
                error = svc.updatePayment(logisticId, oid, paymentStatus, method);
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }

    if (error == null && logisticId != null) {
        try {
            LogisticsService svc = new LogisticsService();
            LoadResult data = svc.loadData(logisticId);
            error = data.error;
            if (error == null) {
                unclaimed = data.unclaimed;
                myOrders = data.myOrders;
                statusMap = data.statusMap;
                warehousesByOrder = data.warehousesByOrder;
                maxCapacity = data.maxCapacity;
                currentLoad = data.currentLoad;
                vehicleTypeName = data.vehicleTypeName;
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Logistics Orders</title>
        <link rel="stylesheet" href="logisticsOrderView.css">
    </head>
    <body>
        <h1>Logistics Orders</h1>
        <p class="muted">Logistics ID: <%= logisticId != null ? logisticId : "N/A" %></p>
        <p class="muted">Load: <%= currentLoad %> <%= maxCapacity != null ? "/ " + maxCapacity : "" %><%= vehicleTypeName != null ? " (" + esc(vehicleTypeName) + ")" : "" %></p>
        <p><a href="logisticsView.jsp?<%= logisticId != null ? "logisticID=" + logisticId : "" %>">My logistics profile</a></p>

        <% if (error != null) { %>
            <p style="color:#b91c1c;font-weight:600;"><%= esc(error) %></p>
        <% } else { %>
            <h2>Unclaimed orders</h2>
            <% if (unclaimed.isEmpty()) { %>
                <p class="muted">No unassigned orders.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Client</th>
                            <th>Warehouses</th>
                            <th>Delivery</th>
                            <th>Qty</th>
                            <th>Total</th>
                            <th>Payment</th>
                            <th>Receipt</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : unclaimed) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td><%= esc(r.clientName) %></td>
                                <td>
                                    <%
                                        List<WarehouseStop> stops = warehousesByOrder.get(r.orderId);
                                        if (stops == null || stops.isEmpty()) {
                                    %>
                                        <span class="muted">Not set</span>
                                    <%
                                        } else {
                                            for (WarehouseStop ws : stops) {
                                    %>
                                        <div>
                                            <strong><%= esc(ws.city != null ? ws.city : "Warehouse") %></strong>
                                            <% if (ws.address != null) { %><br><span class="muted"><%= esc(ws.address) %></span><% } %>
                                            <% if (ws.name != null) { %><br><span class="muted"><%= esc(ws.name) %></span><% } %>
                                        </div>
                                    <%
                                            }
                                        }
                                    %>
                                </td>
                                <td>
                                    <%= esc(r.deliveryCity != null ? r.deliveryCity : "Unknown") %>
                                    <% if (r.address != null) { %><br><span class="muted"><%= esc(r.address) %></span><% } %>
                                </td>
                                <td><%= r.totalQty %></td>
                                <td>PHP <%= r.totalPrice %></td>
                                <td>
                                    <div><strong><%= esc(r.paymentMethod != null ? r.paymentMethod : "N/A") %></strong></div>
                                    <div class="muted"><%= esc(r.paymentStatus != null ? r.paymentStatus : "unknown") %></div>
                                </td>
                                <td>
                                    <% if (r.paymentMethod != null && "cod".equalsIgnoreCase(r.paymentMethod)) { %>
                                        <a href="logisticsReceipt.jsp?orderID=<%= r.orderId %>&logisticID=<%= logisticId %>">Receipt</a>
                                    <% } else { %>
                                        <span class="muted">N/A</span>
                                    <% } %>
                                </td>
                                <td class="actions">
                                    <form method="post" action="logisticsOrderView.jsp?logisticID=<%= logisticId %>">
                                        <input type="hidden" name="orderID" value="<%= r.orderId %>">
                                        <input type="hidden" name="action" value="claim">
                                        <button type="submit" class="btn">Claim</button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>

            <h2>My orders</h2>
            <% if (myOrders.isEmpty()) { %>
                <p class="muted">No orders assigned to you.</p>
            <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Order</th>
                            <th>Date</th>
                            <th>Client</th>
                            <th>Warehouses</th>
                            <th>Delivery</th>
                            <th>Qty</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Payment</th>
                            <th>Receipt</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (OrderRow r : myOrders) { %>
                            <tr>
                                <td>#<%= r.orderId %></td>
                                <td><%= r.orderDate != null ? r.orderDate.toString() : "N/A" %></td>
                                <td><%= esc(r.clientName) %></td>
                                <td>
                                    <%
                                        List<WarehouseStop> stops = warehousesByOrder.get(r.orderId);
                                        if (stops == null || stops.isEmpty()) {
                                    %>
                                        <span class="muted">Not set</span>
                                    <%
                                        } else {
                                            for (WarehouseStop ws : stops) {
                                    %>
                                        <div>
                                            <strong><%= esc(ws.city != null ? ws.city : "Warehouse") %></strong>
                                            <% if (ws.address != null) { %><br><span class="muted"><%= esc(ws.address) %></span><% } %>
                                            <% if (ws.name != null) { %><br><span class="muted"><%= esc(ws.name) %></span><% } %>
                                        </div>
                                    <%
                                            }
                                        }
                                    %>
                                </td>
                                <td>
                                    <%= esc(r.deliveryCity != null ? r.deliveryCity : "Unknown") %>
                                    <% if (r.address != null) { %><br><span class="muted"><%= esc(r.address) %></span><% } %>
                                </td>
                                <td><%= r.totalQty %></td>
                                <td>PHP <%= r.totalPrice %></td>
                                <td>
                                    <form method="post" action="logisticsOrderView.jsp?logisticID=<%= logisticId %>" style="display:flex; gap:6px; align-items:center;">
                                        <input type="hidden" name="orderID" value="<%= r.orderId %>">
                                        <input type="hidden" name="action" value="status">
                                        <select name="statusID">
                                            <% 
                                                boolean paymentCleared = r.paymentStatus != null && "paid".equalsIgnoreCase(r.paymentStatus);
                                                for (Map.Entry<Integer,String> e : statusMap.entrySet()) {
                                                    String label = e.getValue();
                                                    if ("selecting driver".equalsIgnoreCase(label)) { continue; }
                                                    boolean isCompleteStatus = label != null && (label.toLowerCase().contains("complete") || "delivered".equalsIgnoreCase(label));
                                                    String disableAttr = (isCompleteStatus && !paymentCleared) ? "disabled" : "";
                                                    String titleAttr = (isCompleteStatus && !paymentCleared) ? "title=\"Set payment to paid before completing\"" : "";
                                            %>
                                                <option value="<%= e.getKey() %>" <%= e.getKey() == r.statusId ? "selected" : "" %> <%= disableAttr %> <%= titleAttr %>><%= esc(label) %></option>
                                            <% } %>
                                        </select>
                                        <button type="submit" class="btn secondary" onclick="return confirm('Update status for order #<%= r.orderId %>?');">Update</button>
                                    </form>
                                    <% if (r.paymentStatus == null || !"paid".equalsIgnoreCase(r.paymentStatus)) { %>
                                        <div class="muted" style="margin-top:4px;">Complete/Delivered requires payment marked as paid.</div>
                                    <% } %>
                                </td>
                                <td>
                                    <form method="post" action="logisticsOrderView.jsp?logisticID=<%= logisticId %>" style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                                        <input type="hidden" name="orderID" value="<%= r.orderId %>">
                                        <input type="hidden" name="action" value="payment">
                                        <input type="hidden" name="paymentMethod" value="<%= r.paymentMethod != null ? esc(r.paymentMethod) : "" %>">
                                        <select name="paymentStatus">
                                            <option value="paid" <%= "paid".equalsIgnoreCase(r.paymentStatus) ? "selected" : "" %>>Paid</option>
                                            <option value="unpaid" <%= "unpaid".equalsIgnoreCase(r.paymentStatus) ? "selected" : "" %>>Unpaid</option>
                                        </select>
                                        <span class="muted"><%= r.paymentMethod != null ? esc(r.paymentMethod) : "Method?" %></span>
                                        <button type="submit" class="btn secondary" onclick="return confirm('Update payment for order #<%= r.orderId %>?');">Save</button>
                                    </form>
                                    <div class="muted" style="margin-top:4px;">
                                        Amount: <%= r.paymentAmount != null ? r.paymentAmount : "N/A" %>
                                    </div>
                                </td>
                                <td>
                                    <% if (r.paymentMethod != null && "cod".equalsIgnoreCase(r.paymentMethod)) { %>
                                        <a href="logisticsReceipt.jsp?orderID=<%= r.orderId %>&logisticID=<%= logisticId %>">Receipt</a>
                                    <% } else { %>
                                        <span class="muted">N/A</span>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        <% } %>
    </body>
</html>
