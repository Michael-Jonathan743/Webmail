<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Antso Video</title>
	<link rel="stylesheet" href="Appel.css">
</head>
<body>

	<h2>Antso Video</h2>

	<div class="videos">
		<div class="video-container">
			<% 
				Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
				String nomUtilisateur = (user != null) ? user.getUsername() : "tsy fantatra";
			%>
			<p>Izaho: <%= nomUtilisateur %></p>
			<video id="localVideo" autoplay muted playsinline></video>
		</div>

		<div class="video-container">
			<%
				String cible = (String) request.getAttribute("cible");
				if (cible == null) {
					cible = "Ilay mandray ny antsonao";
				}
			%>
			<p>Izy: <%= cible %></p>
			<video id="remoteVideo" autoplay playsinline></video>
		</div>
	</div>

	<div class="controls">
		<button id="callButton">Antsoina</button>
		<button id="hangupButton" disabled>Tapahina</button>
	</div>

	<p id="status">Statut : Miandry...</p>

	<script>
		const params = new URLSearchParams(window.location.search);

		window.MY_USER = "<%= nomUtilisateur %>"; 
		window.TARGET_USER = new URLSearchParams(window.location.search).get("to");
		window.AUTO_ANSWER = params.get("autoAnswer") === "true";
		
		window.SERVER_IP = "10.80.51.207"
	</script>
	
	<script src="Appel.js"></script>
	
	<br>
	<a href="dossier?folder=INBOX" class="return-link">Miverina</a>

</body>
</html>