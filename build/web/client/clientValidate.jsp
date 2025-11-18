<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="client.ClientValidator" %>
<%@ page import="java.io.PrintWriter" %>
<%
    String clientIdParam = request.getParameter("clientID");
    Integer clientId = null;
    String error = null;
    boolean valid = false;

    try {
        clientId = Integer.parseInt(clientIdParam != null ? clientIdParam.trim() : "");
    } catch (NumberFormatException ex) {
        error = "Client ID must be numeric.";
    }

    if (error == null && clientId != null) {
        ClientValidator.Result res = ClientValidator.validateActiveClient(clientId);
        valid = res.valid;
        error = res.error;
    }

    response.setContentType("application/json");
    PrintWriter outWriter = response.getWriter();
    if (valid) {
        outWriter.print("{\"valid\":true}");
    } else {
        String safeError = error != null ? error.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", " ").replace("\n", " ") : "Client ID is invalid.";
        outWriter.print("{\"valid\":false,\"error\":\"" + safeError + "\"}");
    }
    outWriter.flush();
%>
