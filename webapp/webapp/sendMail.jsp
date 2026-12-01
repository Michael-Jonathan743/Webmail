<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Alefaso ny Hafatrao</title>
<style>
		:root {
			--miel-clair: #FFF9E6;
			--miel-fonce: #F4D03F;
			--ambre: #E6A817;
			--marron-doux: #6B4226;
			--marron-texte: #3E2723;
			--blanc-casse: #FFFDF5;
		}

		body {
			background-color: var(--miel-clair);
			font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
			color: var(--marron-texte);
			margin: 0;
			padding: 0;
			display: flex;
			justify-content: center;
			align-items: center;
			min-height: 100vh;
		}

		.container {
			background-color: var(--blanc-casse);
			border-radius: 16px;
			box-shadow: 0 10px 30px rgba(107, 66, 38, 0.15);
			padding: 40px;
			width: 100%;
			max-width: 500px;
			border-top: 8px solid var(--ambre);
		}

		h2 {
			text-align: center;
			color: var(--marron-doux);
			margin-top: 0;
			margin-bottom: 30px;
			font-size: 1.8em;
			letter-spacing: 1px;
		}

		.error-box {
			background-color: #ffe6e6;
			color: #d8000c;
			padding: 15px;
			border-radius: 8px;
			border-left: 5px solid #d8000c;
			margin-bottom: 20px;
			font-weight: bold;
			text-align: center;
		}

		form {
			display: flex;
			flex-direction: column;
			gap: 20px;
		}

		.form-group {
			display: flex;
			flex-direction: column;
			gap: 8px;
		}

		label {
			font-weight: 600;
			color: var(--marron-doux);
			font-size: 0.95em;
		}

		input[type="text"], 
		textarea {
			padding: 12px 15px;
			border: 2px solid #e0d0b8;
			border-radius: 8px;
			background-color: var(--miel-clair);
			color: var(--marron-texte);
			font-size: 1em;
			font-family: inherit;
			transition: all 0.3s ease;
			outline: none;
		}

		input[type="text"]:focus, 
		textarea:focus {
			border-color: var(--ambre);
			background-color: #fff;
			box-shadow: 0 0 0 4px rgba(230, 168, 23, 0.2);
		}

		textarea {
			resize: vertical;
			min-height: 120px;
		}

		button {
			background-color: var(--ambre);
			color: white;
			border: none;
			padding: 14px;
			font-size: 1.1em;
			font-weight: bold;
			border-radius: 8px;
			cursor: pointer;
			transition: background-color 0.3s ease, transform 0.1s ease;
			box-shadow: 0 4px 10px rgba(230, 168, 23, 0.3);
			margin-top: 10px;
		}

		button:hover {
			background-color: var(--miel-fonce);
			transform: translateY(-2px);
			box-shadow: 0 6px 15px rgba(230, 168, 23, 0.4);
		}

		button:active {
			transform: translateY(0);
		}

		/* Lien de retour */
		.return-link {
			display: block;
			text-align: center;
			margin-top: 20px;
			color: var(--marron-doux);
			text-decoration: none;
			font-weight: 600;
			transition: color 0.3s;
		}

		.return-link:hover {
			color: var(--ambre);
			text-decoration: underline;
		}
	</style>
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

		<a href="dossier?folder=INBOX" class="return-link">← Miverina</a>
	</div>

</body>
</html>