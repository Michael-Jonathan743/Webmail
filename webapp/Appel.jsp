<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Antso Video</title>
	<style>
		:root {
			--miel-clair: #FFF9E6;
			--miel-fonce: #F4D03F;
			--ambre: #E6A817;
			--marron-doux: #6B4226;
			--marron-texte: #3E2723;
			--blanc-casse: #FFFDF5;
			--ombre: rgba(107, 66, 38, 0.15);
		}

		body {
			background-color: var(--miel-clair);
			font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
			color: var(--marron-texte);
			margin: 0;
			padding: 20px;
			display: flex;
			flex-direction: column;
			align-items: center;
			min-height: 100vh;
		}

		h2 {
			color: var(--marron-doux);
			font-size: 2em;
			margin-bottom: 30px;
			text-shadow: 1px 1px 2px rgba(0,0,0,0.1);
		}

		.videos {
			display: flex;
			justify-content: center;
			gap: 30px;
			margin-bottom: 30px;
			flex-wrap: wrap;
		}

		.video-container {
			background-color: var(--blanc-casse);
			padding: 15px;
			border-radius: 16px;
			box-shadow: 0 8px 20px var(--ombre);
			border-top: 5px solid var(--ambre);
			display: flex;
			flex-direction: column;
			align-items: center;
		}

		.video-container p {
			margin: 0 0 10px 0;
			font-weight: bold;
			color: var(--marron-doux);
			font-size: 1.1em;
		}

		video {
			width: 400px;
			height: 300px;
			background: #2c2c2c;
			border-radius: 8px;
			object-fit: cover;
			box-shadow: inset 0 0 10px rgba(0,0,0,0.5);
		}

		#localVideo {
			border: 3px solid var(--ambre);
			transition: box-shadow 0.3s;
		}
		#localVideo:not([srcObject=""]) {
			box-shadow: 0 0 15px var(--ambre);
		}

		.controls {
			display: flex;
			gap: 20px;
			margin-bottom: 20px;
		}

		button {
			padding: 14px 30px;
			font-size: 1.1em;
			font-weight: bold;
			border: none;
			border-radius: 30px;
			cursor: pointer;
			transition: all 0.3s ease;
			box-shadow: 0 4px 10px rgba(0,0,0,0.1);
		}

		#callButton {
			background-color: var(--ambre);
			color: white;
		}
		#callButton:hover:not(:disabled) {
			background-color: var(--miel-fonce);
			transform: translateY(-2px);
			box-shadow: 0 6px 15px rgba(230, 168, 23, 0.4);
		}

		#hangupButton {
			background-color: #d8000c;
			color: white;
		}
		#hangupButton:hover:not(:disabled) {
			background-color: #a00008;
			transform: translateY(-2px);
		}

		button:disabled {
			opacity: 0.5;
			cursor: not-allowed;
			transform: none;
			box-shadow: none;
		}

		#status {
			background-color: var(--blanc-casse);
			padding: 12px 25px;
			border-radius: 20px;
			font-weight: 600;
			color: var(--marron-doux);
			box-shadow: 0 4px 10px var(--ombre);
			border-left: 5px solid var(--ambre);
			margin-bottom: 20px;
		}

		.return-link {
			color: var(--marron-doux);
			text-decoration: none;
			font-weight: 600;
			transition: color 0.3s;
			padding: 10px 20px;
			border-radius: 8px;
		}

	</style>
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
		
		window.SERVER_IP = "10.80.51.207"
	</script>
	
	<script src="Appel.js"></script>
	
	<br>
	<a href="dossier?folder=INBOX" class="return-link">Miverina</a>

</body>
</html>