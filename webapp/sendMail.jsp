<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Alefaso ny Hafatrao</title>
	<link rel="stylesheet" href="sendMail.css">
</head>
<body>

	<div class="container">
		<h2>Alefaso ny Hafatrao</h2>

		<% 
			String error = (String) request.getAttribute("error");
			if (error != null) { 
		%>
			<div class="error-box">
				<%= error %>
			</div>
		<% 
			} 
		%>

		<form action="sendMail" method="post">
			
			<div class="form-group">
				<label for="to">Ho an'i :</label>
				<input id="to" name="to" type="text" placeholder="Anarana@ohatra.mg" required>
			</div>
			
			<div class="form-group">
				<label for="object">Voton-dresaka :</label>
				<input id="object" name="object" type="text" placeholder="Fehin'ny zavatra tianao resahina" required>
			</div>
			
			<div class="form-group">
				<label for="message">Hafatra :</label>
				<textarea id="message" name="message" placeholder="Ny hafatrao..." required></textarea>
			</div>
			
			<button type="submit">Alefa ny hafatra</button>
		</form>

		<a href="dossier?folder=INBOX" class="return-link">Miverina</a>
	</div>

</body>
</html>