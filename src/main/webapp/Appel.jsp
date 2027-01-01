<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Antso Video</title>
	<link rel="stylesheet" href="Appel.css">
	<link rel="stylesheet" href="Style.css">
</head>
<body>

	<h2>Antso Video</h2>

	<div class="videos">
		<div class="video-container">
			<%
				Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
				String nomUtilisateur = (user != null) ? user.getUsername() : "tsy fantatra";
				String motDePasseSip = (user != null) ? user.getPassword() : "";
			%>
			<p>Izaho: <%= nomUtilisateur %></p>
			<video id="localVideo" autoplay muted playsinline></video>
		</div>

		<div class="video-container">
			<p>Izy: <span id="remoteName">...</span></p>
			<video id="remoteVideo" autoplay playsinline></video>
		</div>
	</div>

	<div class="controls">
		<button id="callButton">Antsoina</button>
		<button id="hangupButton" disabled>Tapahina</button>
	</div>

	<p id="status">Statut : Miandry...</p>

	<script src="sip.min.js"></script>
	<script>
		window.MY_EXTENSION = "<%= nomUtilisateur %>";
		window.MY_PASSWORD = "<%= motDePasseSip %>";
		window.ASTERISK_WS = "wss://172.20.134.207:8089/ws";
		window.TARGET_EXTENSION = new URLSearchParams(window.location.search).get("to") || "jonathan";
		window.IS_INCOMING_CALL = new URLSearchParams(window.location.search).get("accept") === "1";
		window.CALLER = sessionStorage.getItem("pendingCaller") || "";
	</script>

	<script src="Appel.js"></script>

	<br>
	<a href="dossier?folder=INBOX" class="return-link">Miverina</a>

</body>
</html>
