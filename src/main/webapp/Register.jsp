<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
	<meta charset="UTF-8">
	<title>Inscription</title>
	<style>
		:root {
			--miel-clair: #FFF9E6;
			--miel-fonce: #F4D03F;
			--ambre: #E6A817;
			--marron-doux: #6B4226;
			--marron-texte: #3E2723;
			--blanc-casse: #FFFDF5;
			--ombre: rgba(107, 66, 38, 0.15);
		}
		body {
			background-color: var(--miel-clair);
			font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
			color: var(--marron-texte);
			margin: 0;
			padding: 20px;
			display: flex;
			justify-content: center;
			align-items: center;
			min-height: 100vh;
		}
		.login-card {
			background-color: var(--blanc-casse);
			padding: 40px;
			border-radius: 16px;
			box-shadow: 0 10px 30px var(--ombre);
			width: 100%;
			max-width: 400px;
			border-top: 8px solid var(--ambre);
			text-align: center;
		}
		h2 {
			color: var(--marron-doux);
			font-size: 2em;
			margin-top: 0;
			margin-bottom: 30px;
			letter-spacing: 1px;
		}
		.error-box {
			background-color: #ffe6e6;
			color: #d8000c;
			padding: 12px;
			border-radius: 8px;
			border-left: 5px solid #d8000c;
			margin-bottom: 20px;
			font-weight: bold;
			font-size: 0.9em;
		}
		form {
			display: flex;
			flex-direction: column;
			gap: 15px;
		}
		input[type="text"],
		input[type="password"] {
			padding: 14px 15px;
			border: 2px solid #e0d0b8;
			border-radius: 8px;
			background-color: var(--miel-clair);
			color: var(--marron-texte);
			font-size: 1em;
			outline: none;
			transition: all 0.3s ease;
		}
		input[type="text"]:focus,
		input[type="password"]:focus {
			border-color: var(--ambre);
			background-color: #fff;
			box-shadow: 0 0 0 4px rgba(230, 168, 23, 0.2);
		}
		input[type="submit"] {
			margin-top: 10px;
			padding: 14px;
			border: none;
			border-radius: 8px;
			background-color: var(--ambre);
			color: white;
			font-size: 1.1em;
			font-weight: bold;
			cursor: pointer;
			transition: background-color 0.3s ease, transform 0.1s ease;
			box-shadow: 0 4px 10px rgba(230, 168, 23, 0.3);
		}
		input[type="submit"]:hover {
			background-color: var(--miel-fonce);
			transform: translateY(-2px);
			box-shadow: 0 6px 15px rgba(230, 168, 23, 0.4);
		}
		.link {
			margin-top: 20px;
			font-size: 0.9em;
		}
		.link a {
			color: var(--marron-doux);
			font-weight: bold;
			text-decoration: none;
		}
		.link a:hover {
			text-decoration: underline;
		}
	</style>
</head>
<body>
	<div class="login-card">
		<h2>Fisoratana anarana</h2>

		<%
			String erreur = (String) request.getAttribute("erreur");
			if (erreur != null) {
		%>
			<div class="error-box"><%= erreur %></div>
		<%
			}
		%>

		<form method="post" action="register">
			<input type="text" name="nom" placeholder="Anarana" required>
			<input type="text" name="mail" placeholder="Adiresy mailaka" required>
			<input type="password" name="password" placeholder="Hafatra miafina" required>
			<input type="password" name="confirm" placeholder="Hamafiso ny hafatra" required>
			<input type="submit" value="Misoratra">
		</form>

		<div class="link">
			Efa manana kaonty ? <a href="Login.jsp">Midira</a>
		</div>
	</div>
</body>
</html>