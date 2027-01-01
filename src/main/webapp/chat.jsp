<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="classe.Utilisateur" %>
<html lang="fr">
	<head>
	    <meta charset="UTF-8">
	    <title>Webmail - Discussions</title>
	    <link rel="stylesheet" href="Style.css">
	</head>
	
	<body class="chat-page">

		<div class="chat-container">
		
		    <div class="sidebar">
		    	<a href="dossier?folder=INBOX">
					<img src="images/back.png" alt="back" width="30">
				</a>
		
		        <div class="sidebar-header">
		        	<img alt="Webmiel" src="images/bee.png">
		            <h2> Chat</h2>
		        </div>
		
		        <div class="discussion active"
		             onclick="ouvrirDiscussion(this, 'Resa-Be', 'group', '')">
		            <h4> Resa-Be</h4>
		        </div>
		
		        <div id="contacts-en-ligne">
		        </div>
		
		    </div>
		
		    <div class="chat-main">
		
		        <div class="chat-header">
		            <h3 id="titreDiscussion">Resa-Be</h3>
		            <a id="appelLink" href="Appel.jsp?autoAnswer=true">
						<img src="images/phone.jpeg" alt="phone" width="50">
					</a>
		        </div>
		
		        <div class="messages" id="messages">
		            <p class="welcome">Atomboy ny resaka. </p>
		        </div>
		
		        <div class="chat-input">
		            <input type="text" id="message" placeholder="Sorato ny hafatrao...">
		            <button onclick="envoyer()">></button>
		        </div>
		
		    </div>
		
		</div>

		<script>
			const params = new URLSearchParams(window.location.search);	
		    let type = "group";
		    let dest = "";
		    let pseudo=params.get("pseudo");
		    let socket=null;
		    
		    function actualiserContactsEnLigne(liste) 
		    {
		    	
				const conteneur = document.getElementById("contacts-en-ligne");
		
		        conteneur.innerHTML = "";
		
		        const pseudos = liste.split(",").filter(p => p.trim() !== "");
		
		        pseudos.forEach(nom => 
		        {
		
		            if (nom === pseudo) {
		                return;
		            }
		
		            const discussion = document.createElement("div");
		            discussion.classList.add("discussion");
		
		            const titre = document.createElement("h4");
		            titre.textContent = nom;
		
		            const description = document.createElement("p");
		            description.textContent = "En ligne";
		
		            discussion.appendChild(titre);
		            discussion.appendChild(description);
		
		            discussion.addEventListener("click", function() 
		            {
		                ouvrirDiscussion(discussion, nom, "private", nom);
		            });
		
		            conteneur.appendChild(discussion);
		        });
		    }
		    
		    function ouvrirDiscussion(element, nom, nouveauType, nouvelleDest) 
		    {
		
		        document.querySelectorAll(".discussion").forEach(d => 
		        {
		            d.classList.remove("active");
		        });
		
		        element.classList.add("active");
		
		        type = nouveauType;
		        dest = nouvelleDest;
		
		        document.getElementById("titreDiscussion").textContent = nom;
		
		        document.getElementById("messages").innerHTML =
		            "<p class='welcome'>Resaka miaraka amin'i " + nom + "</p>";
		            
		        document.getElementById("appelLink").href =
		        	"Appel.jsp?to=" + encodeURIComponent(dest);
		            
		        connecterWebSocket();
		    }    
		    
		    function connecterWebSocket()
		    {
			    if (socket !== null) {
			        socket.close();
			    }
			 
			    const url = (window.location.protocol === "https:" ? "wss://" : "ws://")
			    + window.location.host
			    + "/chat?pseudo=" 
			    + encodeURIComponent(pseudo)
			    + "&type=" + encodeURIComponent(type)
			    + "&dest=" + encodeURIComponent(dest);
			    
			    socket = new WebSocket(url);
			    
			    socket.onopen = function() 
			    {
			    };
			    
			    socket.onmessage = function(event) 
			    {
			        const message = event.data;
		
			        if (message.startsWith("ONLINE:")) 
			        {
			            const liste = message.substring(7);
			            actualiserContactsEnLigne(liste);
		
			        }
			        else 
			        {
			            afficherMessageRecu(message);
			        }
			    };
			    
			    socket.onclose = function() 
			    {
			    };
			    
			    socket.onerror = function(error) {
			        console.log("Erreur WebSocket :", error);
			    };
		    }
		
		    function envoyer() 
		    {
		    	const input = document.getElementById("message");
		        const texte = input.value.trim();        
		        if (texte === "") 
		        {
		            return;
		        }        
		        const message = pseudo + ": " + texte;
		        socket.send(message);        
		        input.value="";
		    }
		    
		    function afficherMessageRecu(message) 
		    {
		
		        const zone = document.getElementById("messages");
		
		        const bienvenue = zone.querySelector(".welcome");
		        if (bienvenue) {
		            bienvenue.remove();
		        }
		
		        const bulle = document.createElement("div");
		        bulle.classList.add("message");
		
		        const separateur = message.indexOf(":");
		
		        let auteur = "";
		        let texte = "";
		
		        if (separateur !== -1) 
		        {
		            auteur = message.substring(0, separateur);            
		            texte = message.substring(separateur + 1);
		            if (auteur === pseudo) 
		            {
		                bulle.classList.add("mine");
		            } 
		            else 
		            {
		                bulle.classList.add("other");
		            }
		       	}
		
		        const nom = document.createElement("strong");
		        nom.textContent = auteur;
		
		        const contenu = document.createElement("p");
		        contenu.textContent = texte;
		        contenu.style.margin = "5px 0 0";
		
		        bulle.appendChild(nom);
		        bulle.appendChild(contenu);
		
		        zone.appendChild(bulle);
		
		        zone.scrollTop = zone.scrollHeight;
		    }
		    window.onload = function() 
		    {
		        connecterWebSocket();
		    };
		
		</script>

		<script src="sip.min.js"></script>
	<%
		Utilisateur sipUserChat = (Utilisateur) session.getAttribute("utilisateur");
		String sipExtChat = (sipUserChat != null) ? sipUserChat.getUsername() : "";
		String sipPwdChat = (sipUserChat != null) ? sipUserChat.getPassword() : "";
	%>
	<script>
		window.SIP_USER = "<%= sipExtChat %>";
		window.SIP_PASSWORD = "<%= sipPwdChat %>";
		window.SIP_WS = "wss://172.20.134.207:8089/ws";
	</script>
	<script src="sip-global.js"></script>
	</body>
</html>
