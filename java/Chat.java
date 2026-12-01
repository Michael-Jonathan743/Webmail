import java.io.IOException;
import java.util.LinkedHashSet;	//nampiako
import jakarta.websocket.server.ServerEndpoint;
import jakarta.websocket.*;
import java.util.Set;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/chat")
public class Chat 
{
	private static Map<Session, Discussion> utilisateurs = new ConcurrentHashMap<>();
	
	private void envoyerListeEnLigne() throws IOException 
	{
	    Set<String> pseudos = new LinkedHashSet<>();	//amzay tsisy doublon

	    for (Discussion d : utilisateurs.values()) 
	    {
	        pseudos.add(d.getPseudo());
	    }

	    String message = "ONLINE:" + String.join(",", pseudos);

	    for (Session session : utilisateurs.keySet()) 
	    {
	        if (session.isOpen()) 
	        {
	            session.getBasicRemote().sendText(message);
	        }
	    }
	}
	
	@OnOpen
	public void connexion(Session session)throws IOException
	{
		
		String pseudo = session.getRequestParameterMap().get("pseudo").get(0);
	    String type = session.getRequestParameterMap().get("type").get(0);
	    String dest = session.getRequestParameterMap().get("dest").get(0);
	    
	    Discussion utilisateur = new Discussion(pseudo, type, dest);
	    
	    utilisateurs.put(session, utilisateur);
	    envoyerListeEnLigne();

	}
	
	@OnMessage
	public void message(String message,Session session)throws IOException 
	{
		Discussion expediteur = utilisateurs.get(session);
		String type= expediteur.getType();
		String dest= expediteur.getDest();
		 
		 if(type.equals("group"))
		 {
			 for (Session utilisateur : utilisateurs.keySet()) 
			 {	
			        if (utilisateur.isOpen()) 
			        {
			            utilisateur.getBasicRemote().sendText(message);
			        }
			 }
		 }
		 else if (type.equals("private"))
		 {
			 for (Map.Entry<Session, Discussion> entree : utilisateurs.entrySet()) {

		            Session sessionDest = entree.getKey();
		            Discussion personne = entree.getValue();

		            if (sessionDest.isOpen() && (personne.getPseudo().equals(dest) || sessionDest.equals(session))) {

		                sessionDest.getBasicRemote().sendText(message);
		            }
		        }
		 }
	}
	
	@OnClose
	public void deconnexion(Session session)throws IOException
	{
		utilisateurs.remove(session);
		envoyerListeEnLigne();
	}
	
	
	
}
