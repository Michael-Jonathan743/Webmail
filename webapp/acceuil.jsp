<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>Webmail</title>
</head>

<body>

	<div class="sidebar">
    	<h2>Webmail</h2>
		<a href="sendMail.jsp">New Mail</a><br>
	   <a href="dossier?folder=INBOX">📥 Inbox</a><br>
	   <a href="dossier?folder=INBOX.Sent">📤 Sent</a><br>
	   <a href="dossier?folder=INBOX.Drafts">📝 Drafts</a><br>
	   <a href="dossier?folder=INBOX.Trash">🗑 Trash</a><br>
	   <a href="dossier?folder=Junk">🚫 Spam</a><br>
	   <a href="dossier?folder=Archive">📁 Archive</a><br>
	</div>
	<div class="content">
        <%
	        String folder = request.getParameter("folder");
	        if (folder == null || folder.isEmpty()) 
	        {
	            folder = "INBOX";
	        }
	        
	        jakarta.mail.Message[] messages = (jakarta.mail.Message[]) request.getAttribute("messages");
	        if (messages == null) 
	        {
	            messages = new Message[0];
	        }
	        %>
	        <table border="1">
	        <tr>
	            <th>Expéditeur</th>
	            <th>Sujet</th>
	            <th>Date</th>
	        </tr>

	        <%
	            for (Message msg : messages) {
	        %>

	        <tr>
	        	<td><%= msg.getFrom()[0] %></td>
	            <td><%= msg.getSubject().toString() %></td>
	            <td><%= msg.getSentDate().toString() %></td>
	        </tr>

	        <%
	            }
	        %>
	    </table>
	    <h2>Dossier : <%=folder%></h2>
    </div>

</body>
</html>