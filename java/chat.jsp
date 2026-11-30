<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>test Chat</title>
</head>
<body>
	<input type="text" id="pseudo" placeholder="Votre pseudo">
	<button onclick="connexion()">Se connecter</button>
	<input type="text" id="message" placeholder="Ton message...">
    <button onclick="envoyer()">Envoyer</button>
    <div id="messages"></div>

    <script>
         
    	let socket;
    	let pseudo;
    	
		function connexion()
		{
			pseudo = document.getElementById("pseudo").value;
			socket = new WebSocket("ws://" + window.location.host + "/Webmail/chat?pseudo="+ encodeURIComponent(pseudo));
			socket.onopen = function() 
	        {
	            console.log("Connexion WebSocket établie !");
	        };
	        socket.onmessage = function(event) 
	        {
	        	let zone = document.getElementById("messages");

	            let nouveauMessage = document.createElement("p");
	            nouveauMessage.textContent = event.data;
	            console.log(pseudo + " : " + event.data);

	            zone.appendChild(nouveauMessage);
	        };
	        socket.onclose = function() {
	            console.log("Connexion fermée !");
	        };

	        socket.onerror = function(error) {
	            console.log("Erreur WebSocket :", error);
	        };
		}
        function envoyer() 
        {
            let message = document.getElementById("message").value;
            if (socket.readyState === WebSocket.OPEN) 
            {
                socket.send(pseudo + ":" + message);
                
            } 
            else 
            {
                console.log("Connexion non disponible !");
            }
        };
        
    </script>
</body>
</html>