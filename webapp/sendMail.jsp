<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Alefaso ny Hafatrao</title>
<link rel="stylesheet" href="style.css">
</head>
<body>

<%String error = (String) request.getAttribute("error");
	if (error != null)
	{%>
		<h2 style="color: red;"><%= error %></h2>
	<%}%>

<form action="sendMail" method="post">
	<label>Ho an'i: </label>
	<input name="to" type="text" placeholder="anarana@ohatra.mg" required>
	
	<label>Voton-dresaka: </label>
	<input name="object" type="text" placeholder="Fehin'ny zavatra tianao resahina" required>
	
	<label>Hafatra: </label>
	<input name="message" type="text" placeholder="Ny hafatrao" required>
	
	<button type="submit">Alefa</button>
</form>

</body>
</html>