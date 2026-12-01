<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>test Chat</title>
</head>
<body>
	<input type="text" id="message" placeholder="Ton message...">
    <button onclick="envoyer()">Envoyer</button>

    <script>
        const socket = new WebSocket("ws://" + window.location.host + "/Webmail/chat");

        socket.onopen = function() 
        {
            console.log("Connexion WebSocket établie !");
        };

        function envoyer() 
        {
            let message = document.getElementById("message").value;
            if (socket.readyState === WebSocket.OPEN) 
            {
                socket.send(message);
            } 
            else 
            {
                console.log("Connexion non disponible !");
            }
        };
        socket.onmessage = function(event) 
        {
        	console.log("Message reçu : " + event.data);
        };
        socket.onclose = function() {
            console.log("Connexion fermée !");
        };

        socket.onerror = function(error) {
            console.log("Erreur WebSocket :", error);
        };
    </script>
</body>
</html>