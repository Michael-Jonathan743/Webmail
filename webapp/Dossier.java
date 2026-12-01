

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
		
		String username="mialy";
		String password="popolila";
		try 
		{
			Store store = session.getStore("imap");
			store.connect("localhost", 143, username, password);
			Folder folder = store.getFolder(dossier);
			folder.open(Folder.READ_ONLY);
			Message[] messages = folder.getMessages();
			request.setAttribute("messages", messages);
			request.setAttribute("mailFolder", folder);		//novaiko
			request.getRequestDispatcher("acceuil.jsp").forward(request, response);	
		}
		catch(Exception e)
		{
			e.printStackTrace();
		}
	}

}
