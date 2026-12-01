<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Antso Video</title>
	<style>
		body { font-family: sans-serif; text-align: center; }
		.videos { display: flex; justify-content: center; gap: 20px; margin: 20px 0; }
		video { width: 400px; height: 300px; background: #000; border-radius: 8px; }
		button { padding: 10px 20px; font-size: 16px; margin: 5px; cursor: pointer; }
		#status { margin-top: 10px; color: #666; }
	</style>
</head>
<body>

	<h2>Antso Video</h2>

	<div class="videos">
		<div>
		<% 
			Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
			String nomUtilisateur = (user != null) ? user.getUsername() : "tsy fantatra";
		%>
			<p><%= nomUtilisateur %></p>
			<video id="localVideo" autoplay playsinline></video>
		</div>
		<div>
		<%
			String cible = (String) request.getAttribute("cible");
			if (cible == null) {
				cible = "Ilay mandray ny antsonao";
			}
		%>
			<p><%= cible %></p>
			<video id="remoteVideo" autoplay playsinline></video>
		</div>
	</div>

	<button id="callButton">Antsoina</button>
	<button id="hangupButton" disabled>Tapahina</button>

	<p id="status">Statut : en attente</p>

	<script>
		const params = new URLSearchParams(window.location.search);

		window.MY_USER = "<%= nomUtilisateur %>"; 
		window.TARGET_USER = new URLSearchParams(window.location.search).get("to");
		
		window.SERVER_IP = "10.184.92.207";
	</script>
	
	<script src="Appel.js"></script>
	<a href="dossier?folder=INBOX.Sent">Miverina</a>

</body>
</html>