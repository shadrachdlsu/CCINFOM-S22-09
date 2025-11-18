<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="farmer.FarmerValidator" %>
<%@ page import="java.io.PrintWriter" %>
<%
    String farmerIdParam = request.getParameter("farmerID");
    Integer farmerId = null;
    String error = null;
    boolean valid = false;

    try {
        farmerId = Integer.parseInt(farmerIdParam != null ? farmerIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Farmer ID must be numeric.";
    }

    if (error == null && farmerId != null) {
        FarmerValidator.Result res = FarmerValidator.validateActiveFarmer(farmerId);
        valid = res.valid;
        error = res.error;
    }

    response.setContentType("application/json");
    PrintWriter outWriter = response.getWriter();
    if (valid) {
        outWriter.print("{\"valid\":true}");
    } else {
        String safeError = error != null ? error.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ") : "Farmer ID is invalid.";
        outWriter.print("{\"valid\":false,\"error\":\"" + safeError + "\"}");
    }
    outWriter.flush();
%>
