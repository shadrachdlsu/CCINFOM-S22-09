/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package client;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class readClient {

    private static final String URL = "jdbc:mysql://localhost:3306/project_ccinfom?useTimezone=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "p@ssword";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException("MySQL JDBC Driver not found.", e);
        }
    }

    public static class ClientRecord {
        private final int id;
        private final String name;
        private final String type;
        private final String city;
        private final String region;
        private final String contact;
        private final String email;
        private final String address;
        private final int status;

        public ClientRecord(int id,
                            String name,
                            String type,
                            String city,
                            String region,
                            String contact,
                            String email,
                            String address,
                            int status) {
            this.id = id;
            this.name = name;
            this.type = type;
            this.city = city;
            this.region = region;
            this.contact = contact;
            this.email = email;
            this.address = address;
            this.status = status;
        }

        public int getId() {
            return id;
        }

        public String getName() {
            return name;
        }

        public String getType() {
            return type;
        }

        public String getCity() {
            return city;
        }

        public String getRegion() {
            return region;
        }

        public String getContact() {
            return contact;
        }

        public String getEmail() {
            return email;
        }

        public String getAddress() {
            return address;
        }

        public int getStatus() {
            return status;
        }
    }

    public List<ClientRecord> fetchClients(String searchTerm) throws SQLException {
        
        
        String trimmed;
        if (searchTerm != null) {
            trimmed = searchTerm.trim();
        } else {
            trimmed = "";
        }
        
        
        boolean hasFilter = !trimmed.isEmpty();

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT c.clientID, c.name, c.contactNumber, c.email, c.address, ");
        sql.append("c.status, ct.clientTypeName, ci.cityName, r.regionName ");
        sql.append("FROM Clients c ");
        sql.append("INNER JOIN ClientTypes ct ON c.clientTypeID = ct.clientTypeID ");
        sql.append("INNER JOIN City ci ON c.cityID = ci.cityID ");
        sql.append("LEFT JOIN Region r ON ci.regionID = r.regionID ");
        if (hasFilter) {
            sql.append("WHERE c.name LIKE ? OR ct.clientTypeName LIKE ? OR ci.cityName LIKE ?");
        }
        sql.append("ORDER BY c.clientID ASC");

        try (Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            if (hasFilter) {
                String pattern = "%" + trimmed + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
            }

            try (ResultSet rs = ps.executeQuery()) {
                List<ClientRecord> clients = new ArrayList<>();
                while (rs.next()) {
                    clients.add(new ClientRecord(
                        rs.getInt("clientID"),
                        rs.getString("name"),
                        rs.getString("clientTypeName"),
                        rs.getString("cityName"),
                        rs.getString("regionName"),
                        rs.getString("contactNumber"),
                        rs.getString("email"),
                        rs.getString("address"),
                        rs.getInt("status")
                    ));
                }
                return clients;
            }
        }
    }

    public List<ClientRecord> fetchClientsSafe(String searchTerm) {
        try {
            return fetchClients(searchTerm);
        } catch (SQLException e) {
            e.printStackTrace();
            return Collections.emptyList();
        }
    }
}
