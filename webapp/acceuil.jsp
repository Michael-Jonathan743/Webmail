<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="classe.Utilisateur" %>
<html>
<head>
	<meta charset="UTF-8">
	<title>Webmail</title>
	<link rel="stylesheet" href="Style.css">
</head>

<body>
	<main class="mainbox">

		<div class="sidebar">
			<h2 class="hwebmail">Webmail</h2>
			<a href="sendMail.jsp" class="inboxlink">Vaovao</a><br>
			<a href="dossier?folder=INBOX" class="inboxlink">Tonga</a><br>
			<a href="dossier?folder=INBOX.Sent" class="inboxlink">Lasa</a><br>
			<a href="dossier?folder=INBOX.Favorites" class="inboxlink">Ze Tiako</a><br>
			<a href="dossier?folder=INBOX.Trash" class="inboxlink">Fako</a><br>
			<a href="dossier?folder=Junk" class="inboxlink">Tsy ilaina</a><br>
			<a href="dossier?folder=INBOX.Archive" class="inboxlink">Tahiry</a><br>		
			<div class="vide"></div>
			
			<a href="logout" class="inboxlink logout-link">Hivoaka</a>
		</div>
		<div class="content">
			<%
				Utilisateur currentUser = (Utilisateur) session.getAttribute("utilisateur");
				String myUsername = "inconnu";
				
				if (currentUser != null) {
					myUsername = currentUser.getUsername();
				}
				
				String folder = request.getParameter("folder");
				if (folder == null || folder.isEmpty()) 
				{
					folder = "INBOX";
				}
				Folder mailFolder= (Folder) request.getAttribute("mailFolder");	//nampiako
				UIDFolder uidFolder= (UIDFolder) mailFolder; //nampiako
				
				jakarta.mail.Message[] messages = (jakarta.mail.Message[]) request.getAttribute("messages");
				if (messages == null) 
				{
					messages = new Message[0];
				}
			%>
			<form id="formMail" method="post" action="afficher.jsp">			<!-- novaiko -->
					<input type="hidden" name="id" id= "idMail">
					<input type="hidden" name="folder" id="folderMail">
					<input type="hidden" name="nom" id="nomMail">
			</form>
			<div class="folderHeader">
				<h2><%=folder%></h2>
				<a href="chat.jsp?pseudo=<%= URLEncoder.encode(myUsername, "UTF-8") %>">
					<img class="chaticon" alt="Chat" src="images/chat.png">
				</a>
				
			</div>
								<!-- novaiko -->
			
			<table class="inboxtable" border="1">
				<tr>
					<th class="topline">Mpandefa</th>
					<th class="topline">Voton-dresaka</th>
					<th class="topline">Daty</th>
					<th class="topline">Azo atao</th>
				</tr>				
				<%
					for (Message msg : messages) {
						long uid = uidFolder.getUID(msg);	//nampiako
						String fromRaw = msg.getFrom()[0].toString();
						String fromUser = fromRaw;
						int atPos = fromRaw.indexOf("@");

						if (atPos > 0) {
							int start = fromRaw.lastIndexOf("<", atPos) + 1;
							fromUser = fromRaw.substring(start, atPos);
						}
						
						request.setAttribute("cible", fromUser);
				%>

				<tr>
					<td onclick="ouvrir(<%=uid%>, '<%=folder%>', '<%=fromUser%>')"><%= msg.getFrom()[0] %></td>
					<td onclick="ouvrir(<%=uid%>, '<%=folder%>', '<%=fromUser%>')"><%= msg.getSubject().toString() %></td>
					<td onclick="ouvrir(<%=uid%>, '<%=folder%>', '<%=fromUser%>')"><%= msg.getSentDate().toString() %></td>
					<td>
						<div>
							<div class="open_button" id="action_button">
								<form method="post" action="supprimer">
									<input type="hidden" name="id" value= "<%=uid%>">
									<input type="hidden" name="folder" value="<%= folder %>">
									<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">
									<button type="submit">
										<img class="icon" alt="Icone suppr" src="images/bin.png">
									</button>           	
								</form>
							</div>
							<form method="post" action="archiver">
								<input type="hidden" name="id" value= "<%=uid%>">
								<input type="hidden" name="folder" value="<%= folder %>">
								<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">
								<button type="submit">
									<img class="icon" alt="Icone archive" src="images/folder.png">
								</button>           	
							</form>
	
							<form method="post" action="favorite">
								<input type="hidden" name="id" value= "<%=uid%>">
								<input type="hidden" name="folder" value="<%= folder %>">
								<input type="hidden" name="nom" value="<%=msg.getFrom()[0]%>">
								<button type="submit">
									<img class="icon" alt="Icone favorite" src="images/star.png">
								</button>           	
							</form>
							<form method="post" action="spam">
								<input type="hidden" name="id" value= "<%=uid%>">
								<input type="hidden" name="folder" value="<%= folder %>">
								<button type="submit" id="action_button">
									<img class="icon" alt="Icone spam" src="images/email.png">
								</button>           	
							</form>
							
							<a href="Appel.jsp?to=<%= URLEncoder.encode(fromUser, "UTF-8") %>">
								<img src="images/phone.jpeg" alt="phone" width="30">
							</a>
						</div>
					</td>
				</tr>

				<%
					}
				%>
			</table>
			
		</div>
	</main>
	<script>			<!-- novaiko -->
		function ouvrir(id,folder,exp)
		{
			document.getElementById("idMail").value=id;
			document.getElementById("folderMail").value=folder;
			document.getElementById("nomMail").value=exp;
			document.getElementById("formMail").submit();
		}
	</script>
	<script>
		const myUser = "<%= myUsername %>";
		
		const ws = new WebSocket("ws://" + window.location.host + "/signal?user=" + myUser);
		
		ws.onmessage = (event) => {
			const data = event.data;
			const firstPipe = data.indexOf("|");
			if (firstPipe === -1) return;
			
			const sender = data.substring(0, firstPipe);
			const rest = data.substring(firstPipe + 1);
			const secondPipe = rest.indexOf("|");
			if (secondPipe === -1) return;
			
			const type = rest.substring(0, secondPipe);
	
			if (type === "offer") {
				const accepter = confirm("📞 " + sender + " di miantso anao. Raisina ve ?");
				
				if (accepter) {
					window.location.href = "Appel.jsp?to=" + sender + "&autoAnswer=true";
				} else {
					ws.send(sender + "|hangup|{}");
				}
			}
		};
</script>
</body>
</html>