package controller;

import jakarta.mail.*;
import java.util.Properties;

public class Dove 
{

	public static Store recuperation_tous(String username, String password)throws MessagingException 
	{
			Properties props = new Properties();
	
	        props.put("mail.store.protocol", "imap");
	        props.put("mail.imap.host", "localhost");
	        props.put("mail.imap.port", "143");
	        props.put("mail.imap.ssl.enable", "false");
	
	        Session session = Session.getInstance(props);
	
	        Store store = session.getStore("imap");
	
	        store.connect("localhost", 143, username, password);
	        return store;
	}
    public static Folder recuperation_dossier(String nom_dossier, Store store) throws MessagingException 
    {
        Folder folder = store.getFolder(nom_dossier);

        folder.open(Folder.READ_ONLY);

        return folder;
    }

    public static Message[] messages(Folder dossier) throws MessagingException 
    {

        Message[] messages = dossier.getMessages();

        return messages;
    }
}