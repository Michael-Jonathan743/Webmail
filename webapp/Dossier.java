package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import jakarta.mail.*;
import java.util.Properties;
import jakarta.mail.Session;

@WebServlet("/dossier")
public class Dossier extends HttpServlet 
{
	private static final long serialVersionUID = 1L;
       
    public Dossier() 
    {
        super();
        // TODO Auto-generated constructor stub
    }

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException 
	{
		String dossier= request.getParameter("folder");
		Properties props = new Properties();

		props.put("mail.store.protocol", "imap");
		props.put("mail.imap.host", "localhost");
		props.put("mail.imap.port", "143");
		props.put("mail.imap.ssl.enable", "false");
		Session session = Session.getInstance(props);
		
		String username="brady";
		String password="rhbl8250";
		try 
		{
			Store store = session.getStore("imap");
			store.connect("localhost", 143, username, password);
			Folder folder = store.getFolder(dossier);
			
			//debut de gérer spam
			folder.open(Folder.READ_WRITE);

			if ("INBOX".equals(dossier))
			{
				Folder junk = store.getFolder("Junk");
				if (!junk.exists()) junk.create(Folder.HOLDS_MESSAGES);

				for (Message m : folder.getMessages())
				{
					String sujet = m.getSubject() == null ? "" : m.getSubject().toLowerCase();
					boolean suspect = sujet.contains("gratuit") || sujet.contains("vous avez gagné");

					if (suspect && !m.getFlags().contains("NonSpam"))
					{
						folder.copyMessages(new Message[] { m }, junk);
						m.setFlag(Flags.Flag.DELETED, true);
					}
				}
				folder.expunge();
			}
			//fin de gérer spam

			Message[] messages = folder.getMessages();
			request.setAttribute("messages", messages);
			request.setAttribute("mailFolder", folder);		
			request.getRequestDispatcher("acceuil.jsp").forward(request, response);	//novaiko
		}
		catch(Exception e)
		{
			e.printStackTrace();
		}
	}

}