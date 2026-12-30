import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/signal")
public class SignalEndpoint {
	private static final Map<String, Session> sessions = new ConcurrentHashMap<>();

	@OnOpen
	public void onOpen(Session session) {
		String query = session.getQueryString();
		
		if (query == null || !query.startsWith("user=")) {
			System.err.println("Connexion refusee : parametre 'user' manquant.");
			try {
				session.close();
			} catch (IOException e) { }
			return;
		}
		
		String user = query.substring("user=".length());
		sessions.put(user, session);
		System.out.println("Utilisateur connecte au server endpoint: " + user);
	}

	@OnMessage
	public void onMessage(String message, Session session) {
		String[] parts = message.split("\\|", 3);
		
		if (parts.length < 3) {
			System.err.println("Message invalide recu : " + message);
			return;
		}

		String targetUser = parts[0];
		String type = parts[1];
		String payload = parts[2];

		Session targetSession = sessions.get(targetUser);
		if (targetSession == null || !targetSession.isOpen()) {
			System.err.println("Destinataire introuvable ou deconnecte : " + targetUser);
			
			try {
				session.getBasicRemote().sendText("error|{\"hafatra\":\"Utilisateur " + targetUser + " Tsy tratra antso\"}");
			} catch (IOException e) { }
			
			return;
		}

		try {
			String sender = findUserBySession(session);
			targetSession.getBasicRemote().sendText(sender + "|" + type + "|" + payload);
		} catch (IOException e) {
			System.err.println("Erreur lors de l'envoi a " + targetUser + " : " + e.getMessage());
		}
	}

	@OnClose
	public void onClose(Session session) {
		String user = findUserBySession(session);
		if (user != null) {
			sessions.remove(user);
			System.out.println("Utilisateur deconnecte : " + user);
		}
	}

	@OnError
	public void onError(Session session, Throwable t) {
		System.err.println("Erreur WebSocket : " + t.getMessage());
		t.printStackTrace();
	}

	private String findUserBySession(Session session) {
		for (Map.Entry<String, Session> entry : sessions.entrySet()) {
			if (entry.getValue().equals(session)) {
				return entry.getKey();
			}
		}
		return null;
	}
}