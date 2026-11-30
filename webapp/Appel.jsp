<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Appel Vidéo WebRTC</title>
	<style>
		body { font-family: sans-serif; text-align: center; }
		.videos { display: flex; justify-content: center; gap: 20px; margin: 20px 0; }
		video { width: 400px; height: 300px; background: #000; border-radius: 8px; }
		button { padding: 10px 20px; font-size: 16px; margin: 5px; cursor: pointer; }
		#status { margin-top: 10px; color: #666; }
	</style>
</head>
<body>

	<h2>Appel Vidéo</h2>

	<div class="videos">
		<div>
			<p>Vous</p>
			<video id="localVideo" autoplay playsinline></video>
		</div>
		<div>
			<p>Votre correspondant</p>
			<video id="remoteVideo" autoplay playsinline></video>
		</div>
	</div>

	<button id="callButton">Appeler</button>
	<button id="hangupButton" disabled>Raccrocher</button>

	<p id="status">Statut : en attente</p>

	<% 
		Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
		String nomUtilisateur = (user != null) ? user.getUsername() : "inconnu";
	%>

	<script>
		const params = new URLSearchParams(window.location.search);

		window.MY_USER = "<%= nomUtilisateur %>"; 
		window.TARGET_USER = new URLSearchParams(window.location.search).get("to");
		
		window.SERVER_IP = "10.184.92.207";
	</script>
	
	<script src="Appel.js"></script>

</body>
</html>