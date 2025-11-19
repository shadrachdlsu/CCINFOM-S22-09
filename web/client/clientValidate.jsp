<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="client.ClientValidator" %>
<%@ page import="java.io.PrintWriter" %>
<%! 
    private String jsonEscape(String value) {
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
    String error = null;
    boolean valid = false;
    Integer clientId = null;

    if (clientIdParam == null || clientIdParam.trim().isEmpty()) {
        error = "Client ID is required.";
    } else {
        try {
            clientId = Integer.parseInt(clientIdParam.trim());
        } catch (NumberFormatException ex) {
            error = "Client ID must be numeric.";
        }
    }

    if (error == null) {
        ClientValidator.Result result = ClientValidator.validateActiveClient(clientId);
        valid = result.valid;
        error = result.error;
    }

    response.setContentType("application/json");
    PrintWriter outWriter = response.getWriter();
    if (valid) {
        outWriter.print("{\"valid\":true}");
    } else {
        String safeError = jsonEscape(error != null ? error : "Client ID is invalid.");
        outWriter.print("{\"valid\":false,\"error\":\"" + safeError + "\"}");
    }
    outWriter.flush();
%>
