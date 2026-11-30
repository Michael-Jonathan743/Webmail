<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Login</title>
<style>
	* {
		box-sizing: border-box;
	}

	body {
		background-color: #000;
		color: #fff;
		margin: 0;
		min-height: 100vh;
		display: flex;
		flex-direction: column;
		justify-content: center;
		align-items: center;
		text-align: center;
		font-family: Arial, sans-serif;
	}

	h2 {
		color: #00ff99;
		margin-bottom: 1.5em;
	}

	form {
		border: 3px solid rgba(255, 255, 255, 0.7);
			: 10px;
		padding: 25px 35px;
		display: flex;
		flex-direction: column;
		gap: 0.8em;
		width: 320px;
	}

	label {
		text-align: left;
		font-size: 0.9em;
		color: #aaa;
	}

	input[type="text"],
	input[type="password"] {
		padding: 0.5em;
		border-radius: 8px;
		border: 1px solid #444;
		background: #1c1f2b;
		color: #fff;
		width: 100%;
	}

	input[type="submit"] {
		margin-top: 0.8em;
		padding: 0.6em;
		border: 3px solid rgba(255, 255, 255, 0.7);
		border-radius: 10px;
		background-color: rgba(0, 0, 0, 0.7);
		color: #fff;
		font-weight: bold;
		cursor: pointer;
		transition: all 0.2s;
	}

	input[type=\"submit\"]:hover {
		border-color: chartreuse;
		color: chartreuse;
	}

	.erreur {
		color: #ff5555;
		margin-bottom: 1em;
		font-weight: bold;
	}
        </style>
</head>
<body class="corps">

	<div class="cadre">
		<div class="formulaire">
			<h2>Login</h2>
		
		    <%
		    	String erreur = (String) request.getAttribute("erreur");
		    	if (erreur != null)
		    	{
		    %>
		        <p style="color:red;"><%= erreur %></p>
		    <% } %>
		    
			<form method="post" action="login">
		        <input type="text" id="mail" name="mail" placeholder="Mail" required>
		      
		        <input type="password" id="password" name="password" placeholder="Password" required>
		
		        <input type="submit" value="Log in">
		    </form>
	    </div>
    </div>
</body>
</html>