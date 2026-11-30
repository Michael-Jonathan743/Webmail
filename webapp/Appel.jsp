<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Antso hifankahitana</title>
	<style>
		body { font-family: sans-serif; text-align: center; }
		.videos { display: flex; justify-content: center; gap: 20px; margin: 20px 0; }
		video { width: 400px; height: 300px; background: #000; border-radius: 8px; }
		button { padding: 10px 20px; font-size: 16px; margin: 5px; cursor: pointer; }
		#status { margin-top: 10px; color: #666; }
	</style>
</head>
<body>

	<h2>Antso hifankahitana</h2>

	<div class="videos">
		<div>
			<p>Izaho</p>
			<video id="localVideo" autoplay muted playsinline></video>
		</div>
		<div>
			<p>Izy</p>
			<video id="remoteVideo" autoplay playsinline></video>
		</div>
	</div>

	<button id="callButton">Antsoina</button>
	<button id="hangupButton" disabled>Tapahina</button>

	<p id="status">Toe-javatra : eo ampiandrasana</p>

	<script src="Appel.js" defer></script>
	
	<a href="acceuil.jsp">Miverina</a>	

</body>
</html>