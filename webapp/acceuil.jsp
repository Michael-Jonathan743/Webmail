<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<html>
<head>
    <meta charset="UTF-8">
    <title>Webmail</title>
    <link rel="stylesheet" href="Style.css">
</head>

<body>
	<main class="mainbox">
		<div class="sidebar">
			<h2 class="hwebmail">Webmail</h2>
			<a href="sendMail.jsp" class="inboxlink">New Mail</a><br>
			<a href="dossier?folder=INBOX" class="inboxlink">📥 Inbox</a><br>
			<a href="dossier?folder=INBOX.Sent" class="inboxlink">📤 Sent</a><br>
			<a href="dossier?folder=INBOX.Drafts" class="inboxlink">📝 Drafts</a><br>
			<a href="dossier?folder=INBOX.Trash" class="inboxlink">🗑 Trash</a><br>
			<a href="dossier?folder=Junk" class="inboxlink">🚫 Spam</a><br>
			<a href="dossier?folder=Archive" class="inboxlink">📁 Archive</a><br>
			<div class="vide"></div>
		</div>
		<div class="content">
	        <%
		        String folder = request.getParameter("folder");
		        if (folder == null || folder.isEmpty()) 
		        {
		            folder = "INBOX";
		        }
				Folder mailFolder= (Folder) request.getAttribute("mailFolder");	//nampiako
		        UIDFolder uidFolder= (UIDFolder) mailFolder; //nampiako
		        
		        jakarta.mail.Message[] messages = (jakarta.mail.Message[]) request.getAttribute("messages");
		        if (messages == null) 
		        {
		            messages = new Message[0];
		        }
		     %>
		        <table class="inboxtable" border="1">
		        <tr>
		            <th class="topline">Expéditeur</th>
		            <th class="topline">Sujet</th>
		            <th class="topline">Date</th>
		            <th class="topline">Action</th>
		        </tr>
	
		        <%
		            for (Message msg : messages) {
						long uid = uidFolder.getUID(msg);	//nampiako
		            	String fromRaw = msg.getFrom()[0].toString();
						String fromUser = fromRaw;
						int atPos = fromRaw.indexOf("@");
						if (atPos > 0) {
							int start = fromRaw.lastIndexOf("<", atPos) + 1;
							fromUser = fromRaw.substring(start, atPos);
						}
		        %>
	
		        <tr>
		        	<td><%= msg.getFrom()[0] %></td>
		            <td><%= msg.getSubject().toString() %></td>
		            <td><%= msg.getSentDate().toString() %></td>
					<td>
			            <form method="post" action="afficher.jsp">		<!--  -->
			            	<input type="hidden" name="id" value= "<%=uid%>">
			            	<input type="hidden" name="folder" value="<%= folder %>">
			            	<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">	<!--  -->
			            	<button type="submit">Ouvrir le message</button>	
			            		<!--  -->            	
			            </form>	<!--  -->
			            <form method="post" action="supprimer">		<!--  -->
			            	<input type="hidden" name="id" value= "<%=uid%>">
			            	<input type="hidden" name="folder" value="<%= folder %>">
			            	<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">	<!--  -->
			            	<button type="submit">Supprimer le message</button>	
			            		<!--  -->            	
			            </form>	
			            <a href="Appel.jsp?me=mialy&to=<%= URLEncoder.encode(fromUser, "UTF-8") %>">
			            	<img src="pexels-phone.jpg" alt="Description" width="60" height="50">
			            </a>
			        </td>
		        </tr>
	
		        <%
		            }
		        %>
		    </table>
		    <h2>Dossier : <%=folder%></h2>
	    </div>
	</main>
</body>
</html>