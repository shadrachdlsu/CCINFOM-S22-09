package logistics;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

public class LogisticsService {
    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASS = "p@ssword";

    public static class OrderRow {
        public long orderId;
        public java.sql.Date orderDate;
        public String clientName;
        public String deliveryCity;
        public String address;
        public String statusName;
        public int statusId;
        public int totalQty;
        public int totalPrice;
        public Long paymentId;
        public String paymentMethod;
        public String paymentStatus;
        public Timestamp paymentDate;
        public BigDecimal paymentAmount;
    }

    public static class WarehouseStop {
        public int storageId;
        public String name;
        public String city;
        public String address;
    }

    public static class LoadResult {
        public List<OrderRow> unclaimed = new ArrayList<>();
        public List<OrderRow> myOrders = new ArrayList<>();
        public Map<Integer, String> statusMap = new LinkedHashMap<>();
        public Map<Long, List<WarehouseStop>> warehousesByOrder = new LinkedHashMap<>();
        public Integer maxCapacity;
        public int currentLoad;
        public String vehicleTypeName;
        public String error;
    }

    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS);
    }

    public String claimOrder(int logisticId, long orderId) {
        String error = null;
        try (Connection conn = getConnection()) {
            // check capacity
            Integer maxCapacity = null;
            int currentLoad = 0;

            String capSql = "SELECT vt.loadlimitKG AS maxLoad FROM logistics l "
                          + "INNER JOIN vehicletypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                          + "WHERE l.logisticID = ?";
            try (PreparedStatement ps = conn.prepareStatement(capSql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        maxCapacity = rs.getInt("maxLoad");
                    } else {
                        return "Logistics record not found.";
                    }
                }
            }

            String loadSql = "SELECT COALESCE(SUM(od.orderQuantity), 0) AS qty "
                           + "FROM orders o "
                           + "INNER JOIN orderdetails od ON od.orderID = o.orderID "
                           + "INNER JOIN orderstatus os ON os.orderStatusID = o.statusID "
                           + "WHERE o.logisticID = ? "
                           + "AND LOWER(os.orderStatusName) NOT IN ('complete','completed','delivered','cancelled')";
            try (PreparedStatement ps = conn.prepareStatement(loadSql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentLoad = rs.getInt("qty");
                    }
                }
            }

            int orderLoad = 0;
            String orderLoadSql = "SELECT COALESCE(SUM(orderQuantity), 0) AS qty FROM orderdetails WHERE orderID = ?";
            try (PreparedStatement ps = conn.prepareStatement(orderLoadSql)) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        orderLoad = rs.getInt("qty");
                    }
                }
            }

            if (maxCapacity != null && (currentLoad + orderLoad) > maxCapacity) {
                error = "Cannot claim order #" + orderId + ": load " + (currentLoad + orderLoad) + " / " + maxCapacity + " exceeds capacity.";
            } else {
                String claimSql = "UPDATE orders SET logisticID = ? WHERE orderID = ? AND logisticID IS NULL";
                try (PreparedStatement ps = conn.prepareStatement(claimSql)) {
                    ps.setInt(1, logisticId);
                    ps.setLong(2, orderId);
                    int updated = ps.executeUpdate();
                    if (updated == 0) {
                        error = "Order already claimed or not found.";
                    } else {
                        // Move status to a driver-in-transit state when a driver claims the ticket.
                        Integer transitStatusId = null;
                        String statusLookup = "SELECT orderStatusID FROM orderstatus "
                                            + "WHERE LOWER(orderStatusName) IN ('driver on the way to warehouse','driver on the way','in-transit','in transit') "
                                            + "   OR LOWER(orderStatusName) LIKE '%driver%' "
                                            + "ORDER BY orderStatusID ASC LIMIT 1";
                        try (PreparedStatement psLookup = conn.prepareStatement(statusLookup);
                             ResultSet rs = psLookup.executeQuery()) {
                            if (rs.next()) {
                                transitStatusId = rs.getInt("orderStatusID");
                            }
                        }
                        if (transitStatusId != null) {
                            try (PreparedStatement psStatus = conn.prepareStatement(
                                     "UPDATE orders SET statusID = ? WHERE orderID = ?")) {
                                psStatus.setInt(1, transitStatusId);
                                psStatus.setLong(2, orderId);
                                psStatus.executeUpdate();
                            }
                        }
                    }
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
        return error;
    }

    public String updateStatus(int logisticId, long orderId, int statusId) {
        String error = null;
        try (Connection conn = getConnection()) {
            String statusName = null;
            try (PreparedStatement ps = conn.prepareStatement("SELECT orderStatusName FROM orderstatus WHERE orderStatusID = ?")) {
                ps.setInt(1, statusId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        statusName = rs.getString("orderStatusName");
                    }
                }
            }
            if (statusName != null && "selecting driver".equalsIgnoreCase(statusName)) {
                return "Updating status to \"Selecting driver\" is not allowed.";
            }

            // Require payment before marking an order complete/delivered
            if (statusName != null) {
                String normalized = statusName.trim().toLowerCase();
                boolean completing = normalized.contains("complete") || "delivered".equals(normalized);
                if (completing) {
                    String paymentCheckSql = "SELECT paymentStatus FROM payments WHERE orderID = ? ORDER BY paymentDate DESC LIMIT 1";
                    try (PreparedStatement ps = conn.prepareStatement(paymentCheckSql)) {
                        ps.setLong(1, orderId);
                        try (ResultSet rs = ps.executeQuery()) {
                            String paymentStatus = null;
                            if (rs.next()) {
                                paymentStatus = rs.getString("paymentStatus");
                            }
                            if (paymentStatus == null || !"paid".equalsIgnoreCase(paymentStatus)) {
                                return "Cannot mark order as complete until payment status is set to paid.";
                            }
                        }
                    }
                }
            }

            String statusSql = "UPDATE orders SET statusID = ? WHERE orderID = ? AND logisticID = ?";
            try (PreparedStatement ps = conn.prepareStatement(statusSql)) {
                ps.setInt(1, statusId);
                ps.setLong(2, orderId);
                ps.setInt(3, logisticId);
                int updated = ps.executeUpdate();
                if (updated == 0) {
                    error = "Unable to update status for this order.";
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
        return error;
    }

    public String updatePayment(int logisticId, long orderId, String newStatus, String methodInput) {
        String error = null;
        if (newStatus == null || newStatus.trim().isEmpty()) {
            return "Payment status is required.";
        }
        try (Connection conn = getConnection()) {
            // ensure assignment
            Integer currentLogistic = null;
            String payerCheckSql = "SELECT logisticID FROM orders WHERE orderID = ?";
            try (PreparedStatement ps = conn.prepareStatement(payerCheckSql)) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        currentLogistic = (Integer) rs.getObject("logisticID");
                    }
                }
            }
            if (currentLogistic == null || currentLogistic != logisticId) {
                return "Order not assigned to you.";
            }

            Long existingPaymentId = null;
            String currentMethod = null;
            BigDecimal currentAmount = BigDecimal.ZERO;
            String findPaymentSql = "SELECT paymentID, paymentMethod, paymentAmount FROM payments WHERE orderID = ? ORDER BY paymentDate DESC LIMIT 1";
            try (PreparedStatement ps = conn.prepareStatement(findPaymentSql)) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        existingPaymentId = rs.getLong("paymentID");
                        currentMethod = rs.getString("paymentMethod");
                        currentAmount = rs.getBigDecimal("paymentAmount");
                    }
                }
            }

            BigDecimal orderAmount = BigDecimal.ZERO;
            String amtSql = "SELECT COALESCE(SUM(orderQuantity * orderPrice),0) AS total FROM orderdetails WHERE orderID = ?";
            try (PreparedStatement ps = conn.prepareStatement(amtSql)) {
                ps.setLong(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        orderAmount = rs.getBigDecimal("total");
                    }
                }
            }

            String methodToUse = (methodInput != null && !methodInput.trim().isEmpty())
                ? methodInput.trim()
                : (currentMethod != null ? currentMethod : "COD");
            BigDecimal amountToUse = (currentAmount != null && currentAmount.compareTo(BigDecimal.ZERO) > 0)
                ? currentAmount
                : orderAmount;

            if (existingPaymentId != null) {
                String updatePaymentSql = "UPDATE payments SET paymentStatus = ?, paymentMethod = ?, paymentAmount = ?, paymentDate = NOW() WHERE paymentID = ?";
                try (PreparedStatement ps = conn.prepareStatement(updatePaymentSql)) {
                    ps.setString(1, newStatus.trim().toLowerCase());
                    ps.setString(2, methodToUse);
                    ps.setBigDecimal(3, amountToUse);
                    ps.setLong(4, existingPaymentId);
                    ps.executeUpdate();
                }
            } else {
                String insertPaymentSql = "INSERT INTO payments (orderID, paymentMethod, paymentAmount, paymentStatus, paymentDate) VALUES (?, ?, ?, ?, NOW())";
                try (PreparedStatement ps = conn.prepareStatement(insertPaymentSql)) {
                    ps.setLong(1, orderId);
                    ps.setString(2, methodToUse);
                    ps.setBigDecimal(3, amountToUse);
                    ps.setString(4, newStatus.trim().toLowerCase());
                    ps.executeUpdate();
                }
            }
        } catch (Exception ex) {
            error = ex.getMessage();
        }
        return error;
    }

    public LoadResult loadData(int logisticId) {
        LoadResult res = new LoadResult();
        try (Connection conn = getConnection()) {
            // capacity / load
            String capSql = "SELECT vt.vehicleTypeName, vt.loadlimitKG AS maxLoad "
                          + "FROM logistics l "
                          + "INNER JOIN vehicletypes vt ON l.vehicleTypeID = vt.vehicleTypeID "
                          + "WHERE l.logisticID = ?";
            try (PreparedStatement ps = conn.prepareStatement(capSql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        res.vehicleTypeName = rs.getString("vehicleTypeName");
                        res.maxCapacity = rs.getInt("maxLoad");
                    }
                }
            }

            String loadSql = "SELECT COALESCE(SUM(od.orderQuantity), 0) AS qty "
                           + "FROM orders o "
                           + "INNER JOIN orderdetails od ON od.orderID = o.orderID "
                           + "INNER JOIN orderstatus os ON os.orderStatusID = o.statusID "
                           + "WHERE o.logisticID = ? "
                           + "AND LOWER(os.orderStatusName) NOT IN ('complete','completed','delivered','cancelled')";
            try (PreparedStatement ps = conn.prepareStatement(loadSql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        res.currentLoad = rs.getInt("qty");
                    }
                }
            }

            // status map
            try (PreparedStatement ps = conn.prepareStatement("SELECT orderStatusID, orderStatusName FROM orderstatus");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    res.statusMap.put(rs.getInt("orderStatusID"), rs.getString("orderStatusName"));
                }
            }

            String baseSelect = "SELECT o.orderID, o.orderDate, o.statusID, o.deliveryAddress, dcity.cityName AS deliveryCity, "
                              + "c.name AS clientName, "
                              + "(SELECT SUM(od.orderQuantity) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalQty, "
                              + "(SELECT SUM(od.orderQuantity * od.orderPrice) FROM orderdetails od WHERE od.orderID = o.orderID) AS totalPrice, "
                              + "(SELECT p.paymentID FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentID, "
                              + "(SELECT p.paymentMethod FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentMethod, "
                              + "(SELECT p.paymentStatus FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentStatus, "
                              + "(SELECT p.paymentAmount FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentAmount, "
                              + "(SELECT p.paymentDate FROM payments p WHERE p.orderID = o.orderID ORDER BY p.paymentDate DESC LIMIT 1) AS paymentDate "
                              + "FROM orders o "
                              + "LEFT JOIN clients c ON o.clientID = c.clientID "
                              + "LEFT JOIN city dcity ON o.deliveryCityID = dcity.cityID ";

            String unclaimedSql = baseSelect + "WHERE o.logisticID IS NULL ORDER BY o.orderDate DESC, o.orderID DESC";
            try (PreparedStatement ps = conn.prepareStatement(unclaimedSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderRow r = new OrderRow();
                    r.orderId = rs.getLong("orderID");
                    r.orderDate = rs.getDate("orderDate");
                    r.statusId = rs.getInt("statusID");
                    r.statusName = res.statusMap.getOrDefault(r.statusId, "Unknown");
                    r.deliveryCity = rs.getString("deliveryCity");
                    r.address = rs.getString("deliveryAddress");
                    r.clientName = rs.getString("clientName");
                    r.totalQty = rs.getObject("totalQty") != null ? rs.getInt("totalQty") : 0;
                    r.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                    r.paymentId = rs.getObject("paymentID") != null ? rs.getLong("paymentID") : null;
                    r.paymentMethod = rs.getString("paymentMethod");
                    r.paymentStatus = rs.getString("paymentStatus");
                    r.paymentDate = rs.getTimestamp("paymentDate");
                    r.paymentAmount = rs.getBigDecimal("paymentAmount");
                    res.unclaimed.add(r);
                }
            }

            String mySql = baseSelect + "WHERE o.logisticID = ? ORDER BY o.orderDate DESC, o.orderID DESC";
            try (PreparedStatement ps = conn.prepareStatement(mySql)) {
                ps.setInt(1, logisticId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        OrderRow r = new OrderRow();
                        r.orderId = rs.getLong("orderID");
                        r.orderDate = rs.getDate("orderDate");
                        r.statusId = rs.getInt("statusID");
                        r.statusName = res.statusMap.getOrDefault(r.statusId, "Unknown");
                        r.deliveryCity = rs.getString("deliveryCity");
                        r.address = rs.getString("deliveryAddress");
                        r.clientName = rs.getString("clientName");
                        r.totalQty = rs.getObject("totalQty") != null ? rs.getInt("totalQty") : 0;
                        r.totalPrice = rs.getObject("totalPrice") != null ? rs.getInt("totalPrice") : 0;
                        r.paymentId = rs.getObject("paymentID") != null ? rs.getLong("paymentID") : null;
                        r.paymentMethod = rs.getString("paymentMethod");
                        r.paymentStatus = rs.getString("paymentStatus");
                        r.paymentDate = rs.getTimestamp("paymentDate");
                        r.paymentAmount = rs.getBigDecimal("paymentAmount");
                        boolean isDone = "completed".equalsIgnoreCase(r.statusName) || r.statusId == 4;
                        if (!isDone) {
                            res.myOrders.add(r);
                        }
                    }
                }
            }

            // warehouses
            Set<Long> orderIds = new LinkedHashSet<>();
            for (OrderRow r : res.unclaimed) orderIds.add(r.orderId);
            for (OrderRow r : res.myOrders) orderIds.add(r.orderId);

            if (!orderIds.isEmpty()) {
                String placeholders = String.join(",", java.util.Collections.nCopies(orderIds.size(), "?"));
                String warehouseSql = "SELECT od.orderID, s.storageID, s.companyName, s.address, c.cityName "
                                    + "FROM orderdetails od "
                                    + "JOIN cropinventory ci ON ci.cropID = od.cropID AND ci.farmerID = od.farmerID "
                                    + "JOIN storage s ON s.storageID = ci.storageID "
                                    + "LEFT JOIN city c ON c.cityID = s.cityID "
                                    + "WHERE od.orderID IN (" + placeholders + ") "
                                    + "GROUP BY od.orderID, s.storageID, s.companyName, s.address, c.cityName";
                try (PreparedStatement ps = conn.prepareStatement(warehouseSql)) {
                    int idx = 1;
                    for (Long oid : orderIds) {
                        ps.setLong(idx++, oid);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            WarehouseStop ws = new WarehouseStop();
                            ws.storageId = rs.getInt("storageID");
                            ws.name = rs.getString("companyName");
                            ws.city = rs.getString("cityName");
                            ws.address = rs.getString("address");
                            long oid = rs.getLong("orderID");
                            res.warehousesByOrder.computeIfAbsent(oid, k -> new ArrayList<>()).add(ws);
                        }
                    }
                } catch (Exception ignore) {
                    // best-effort
                }
            }
        } catch (Exception ex) {
            res.error = ex.getMessage();
        }
        return res;
    }
}
