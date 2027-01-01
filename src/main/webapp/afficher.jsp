<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.Properties" %>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Mail</title>
	<link rel="stylesheet" href="afficher.css">
</head>
<body>
	<% 
		long idMessage= Long.parseLong(request.getParameter("id"));
		String nom_folder= request.getParameter("folder");
		
		Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
		
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/Login.jsp");
			return;
		}
		
		String domain = "mail." + user.getDomain();
		String username = user.getMail();
		String password = user.getPassword();
		
		Properties props = new Properties();
		props.put("mail.store.protocol", "imap");
		props.put("mail.imap.host", domain);
		props.put("mail.imap.port", "143");
		props.put("mail.imap.ssl.enable", "false");
		
		Session sessionMail = Session.getInstance(props);
		Store store = sessionMail.getStore("imap");
		store.connect(domain, 143, username, password);
		
		Folder folder = store.getFolder(nom_folder);
		folder.open(Folder.READ_ONLY);
		
		UIDFolder uidFolder = (UIDFolder) folder;
		
		Message msg = uidFolder.getMessageByUID(idMessage);
	%>

	<div class="mail-card">
		<div class="mail-header">
			<h1>Mail</h1>
			<div class="mail-meta">
				<p><strong>Mpandefa :</strong> <%= msg.getFrom()[0] %></p>
				<p><strong>Voton-dresaka :</strong> <%= msg.getSubject() %></p>
				<p><strong>Daty :</strong> <%= msg.getSentDate() %></p>
			</div>
		</div>

		<div class="mail-content">
			<%
			Object contenu = msg.getContent();

			if (contenu instanceof String) 
			{
			%>
				<p><%= contenu %></p>
			<%
			}
			else if (contenu instanceof java.io.InputStream) 
			{
				java.io.InputStream flux = (java.io.InputStream) contenu;
				byte[] donnees = flux.readAllBytes();
				String texte = new String(donnees, java.nio.charset.StandardCharsets.US_ASCII);
			%>
				<pre><%= texte %></pre>
			<%
				flux.close();
			}
			else 
			{
			%>
				<p>Format de contenu non pris en charge !!</p>
			<%
			}
			%>
		</div>

		<img src="images/back.png" width="20px">
		<a href="dossier?folder=<%= nom_folder %>" class="return-link"> Miverina</a>
	</div>

	<script src="sip.min.js"></script>
	<%
		Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
		String sipExtChat = (user != null) ? user.getUsername() : "";
		String sipPwdChat = (user != null) ? user.getPassword() : "";
	%>
	<script>
		window.SIP_USER = "<%= sipExtChat %>";
		window.SIP_PASSWORD = "<%= sipPwdChat %>";
		window.SIP_WS = "wss://172.20.134.207:8089/ws";
	</script>
	<script src="sip-global.js"></script>
</body>
</html>
