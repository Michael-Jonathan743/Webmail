package controller;

import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/signal")
public class SignalEndpoint {

	// Annuaire : clé = nom d'utilisateur, valeur = sa session WebSocket
	private static final Map<String, Session> sessions = new ConcurrentHashMap<>();

	@OnOpen
	public void onOpen(Session session) {
		// On récupère l'identifiant passé en query string (?user=jonathan)
		String query = session.getQueryString();
		if (query == null || !query.startsWith("user=")) {
			System.err.println("Connexion refusée : paramètre 'user' manquant.");
			try { session.close(); } catch (IOException e) { /* ignore */ }
			return;
		}
		String user = query.substring("user=".length());
		sessions.put(user, session);
		System.out.println("✅ Utilisateur connecté : " + user);
	}

	@OnMessage
	public void onMessage(String message, Session session) {
		// Format attendu : "destinataire|type|payload"
		// Exemple : "mialy|offer|{...}"
		String[] parts = message.split("\\|", 3);
		if (parts.length < 3) {
			System.err.println("Message invalide reçu : " + message);
			return;
		}

		String targetUser = parts[0];
		String type = parts[1];
		String payload = parts[2];

		Session targetSession = sessions.get(targetUser);
		if (targetSession == null || !targetSession.isOpen()) {
			System.err.println("Destinataire introuvable ou déconnecté : " + targetUser);
			// Optionnel : prévenir l'expéditeur que le destinataire est injoignable
			try {
				session.getBasicRemote().sendText("error|{\"message\":\"Utilisateur " + targetUser + " injoignable\"}");
			} catch (IOException e) { /* ignore */ }
			return;
		}

		try {
			// On relaie au destinataire en précisant l'expéditeur
			// (on suppose que l'expéditeur est dans la map)
			String sender = findUserBySession(session);
			targetSession.getBasicRemote().sendText(sender + "|" + type + "|" + payload);
		} catch (IOException e) {
			System.err.println("Erreur lors de l'envoi à " + targetUser + " : " + e.getMessage());
		}
	}

	@OnClose
	public void onClose(Session session) {
		String user = findUserBySession(session);
		if (user != null) {
			sessions.remove(user);
			System.out.println("❌ Utilisateur déconnecté : " + user);
		}
	}

	@OnError
	public void onError(Session session, Throwable t) {
		System.err.println("Erreur WebSocket : " + t.getMessage());
		t.printStackTrace();
	}

	// Méthode utilitaire pour retrouver le nom d'utilisateur à partir de sa session
	private String findUserBySession(Session session) {
		for (Map.Entry<String, Session> entry : sessions.entrySet()) {
			if (entry.getValue().equals(session)) {
				return entry.getKey();
			}
		}
		return null;
	}
}