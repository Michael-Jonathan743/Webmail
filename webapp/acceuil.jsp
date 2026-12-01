<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="classe.Utilisateur" %>
<html>
<head>
	<meta charset="UTF-8">
	<title>Webmail</title>
	<link rel="stylesheet" href="Style.css">
</head>

<body>
	<main class="mainbox">
		<%
			String erreur = (String) request.getAttribute("erreur");
			if (erreur != null) {
		%>
			<h2 style="color: red; text-align: center;"><%= erreur %></h2>
		<%
			}
		%>
		<div class="sidebar">
			<h2 class="hwebmail">Webmail</h2>
			<a href="sendMail.jsp" class="inboxlink">Vaovao</a><br>
			<a href="dossier?folder=INBOX" class="inboxlink">Tonga</a><br>
			<a href="dossier?folder=INBOX.Sent" class="inboxlink">Lasa</a><br>
			<a href="dossier?folder=INBOX.Drafts" class="inboxlink">Vakoraoka</a><br>
			<a href="dossier?folder=INBOX.Trash" class="inboxlink">Fako</a><br>
			<a href="dossier?folder=Junk" class="inboxlink">Tsy ilaina</a><br>
			<a href="dossier?folder=Archive" class="inboxlink">Tahiry</a><br>
			<div class="vide"></div>
		</div>
		<div class="content">
			<%
				Utilisateur currentUser = (Utilisateur) session.getAttribute("utilisateur");
				String myUsername = "inconnu";
				
				if (currentUser != null) {
					myUsername = currentUser.getUsername();
				}
				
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
					<th class="topline">Mpandefa</th>
					<th class="topline">Voton-dresaka</th>
					<th class="topline">Daty</th>
					<th class="topline">Azo atao</th>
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
						
						request.setAttribute("cible", fromUser);
				%>
	
				<tr>
					<td><%= msg.getFrom()[0] %></td>
					<td><%= msg.getSubject().toString() %></td>
					<td><%= msg.getSentDate().toString() %></td>
					<td>
						<form method="post" action="afficher.jsp">
							<input type="hidden" name="id" value= "<%=uid%>">
							<input type="hidden" name="folder" value="<%= folder %>">
							<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">
							<button type="submit">Sokafana</button>           	
						</form>
						<form method="post" action="supprimer">
							<input type="hidden" name="id" value= "<%=uid%>">
							<input type="hidden" name="folder" value="<%= folder %>">
							<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">
							<button type="submit">Fafana</button>           	
						</form>
						<a href="Appel.jsp?to=<%= URLEncoder.encode(fromUser, "UTF-8") %>">Anstoina</a>
					</td>
				</tr>
	
				<%
					}
				%>
			</table>
			<h2>Tahiry : <%=folder%></h2>
		</div>
	</main>
</body>
</html>