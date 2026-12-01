package controller;

import java.io.IOException;
import jakarta.websocket.server.ServerEndpoint;
import jakarta.websocket.*;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/chat")
public class Chat 
{
	private static Set<Session> utilisateurs = ConcurrentHashMap.newKeySet();
	
	@OnOpen
	public void connexion(Session session)
	{
		utilisateurs.add(session);
		System.out.println("Un utilisateur vient de se connecter !");
		System.out.println("ID : " + session.getId());
	}
	
	@OnMessage
	public void message(String message,Session session)throws IOException 
	{
		 System.out.println("Message reçu : " + message);
		 System.out.println("Envoyé par la session : " + session.getId());
		 
		 
		 for (Session utilisateur : utilisateurs) 
		 {

		        if (utilisateur.isOpen()) 
		        {
		            utilisateur.getBasicRemote().sendText(message);
		        }
		 }
	}
	
	@OnClose
	public void deconnexion(Session session)
	{
		utilisateurs.remove(session);
		System.out.println("Un utilisateur vient de se déconnecter !");
	    System.out.println("Nombre d'utilisateurs : " + utilisateurs.size());
	}
	
	
	
}
