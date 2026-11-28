<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%
    if (request.getAttribute("mails") == null) {
        response.sendRedirect("BoiteMailServlet");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Ma boîte mail</title>
    <style>
        body  { font-family: Arial, sans-serif; background-color: rgb(255,255,200); margin: 30px; }
        table { border-collapse: collapse; width: 100%; }
        th, td { background-color: rgb(255,245,220); border: 1px solid #ccc; padding: 8px; text-align: left; }
        th    { background-color: rgb(255,230,180); }
    </style>
</head>
<body>
    <h1>Ma boîte mail</h1>

    <table>
        <tr>
            <th>Destinataire</th>
            <th>Date d'envoi</th>
            <th>Objet</th>
            <th>Message</th>
        </tr>
        <%
            List<String[]> mails = (List<String[]>) request.getAttribute("mails");
            if (mails != null) {
                for (String[] mail : mails) {
        %>
        <tr>
            <td><%= mail[0] %></td>
            <td><%= mail[1] %></td>
            <td><%= mail[2] %></td>
            <td><%= mail[3] %></td>
        </tr>
        <%
                }
            }
        %>
    </table>
</body>
</html>