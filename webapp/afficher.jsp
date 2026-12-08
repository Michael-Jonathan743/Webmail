<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="jakarta.mail.*" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.Properties" %>
<%@ page import="classe.Utilisateur" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Mail</title>
</head>
<body>
	<% 
		long idMessage= Long.parseLong(request.getParameter("id"));
		String nom_folder= request.getParameter("folder");
		
		Properties props = new Properties();
	    props.put("mail.store.protocol", "imap");
	    props.put("mail.imap.host", "mail.joestar.mg");
	    props.put("mail.imap.port", "143");
	    props.put("mail.imap.ssl.enable", "false");
	    
	    Session sessionMail = Session.getInstance(props);
	    Store store = sessionMail.getStore("imap");
	    store.connect("localhost", 143,  "jonathan", "foufoune doree");
	    
	    Folder folder = store.getFolder(nom_folder);
	    folder.open(Folder.READ_ONLY);
	    
	    UIDFolder uidFolder = (UIDFolder) folder;
	    
	    Message msg = uidFolder.getMessageByUID(idMessage);
	%>
	<h1>Mail</h1>

    <p><strong>Expéditeur :</strong> <%= msg.getFrom()[0] %></p>

    <p><strong>Sujet :</strong> <%= msg.getSubject() %></p>

    <p><strong>Date :</strong> <%= msg.getSentDate() %></p>

    <hr>

    <h3>Contenu:</h3>
    <br>
    <%
    Object contenu = msg.getContent();

    if (contenu instanceof String) 
    {
    %>
        <p><%= contenu %></p>
    <%
    }
    else if (contenu instanceof java.io.InputStream) 
    {

        java.io.InputStream flux = (java.io.InputStream) contenu;

        byte[] donnees = flux.readAllBytes();

        String texte = new String(donnees, java.nio.charset.StandardCharsets.US_ASCII);
    %>

        <pre><%= texte %></pre>

    <%
        flux.close();
    }
    else 
    {
    %>

        <p>Format de contenu non pris en charge !! %></p>

    <%
    }
    %>

</body>
</html>												