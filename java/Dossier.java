import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import jakarta.mail.*;
import java.util.Properties;
import jakarta.mail.Session;

import classe.Utilisateur;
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
		HttpSession sessionHttp = request.getSession();
		Utilisateur user = (Utilisateur) sessionHttp.getAttribute("utilisateur");
		
		if (user == null) {
			response.sendRedirect("Login.jsp");
			return;
		}
		
		String dossier= request.getParameter("folder");
		Properties props = new Properties();
		
		String domaine = "mail." + user.getDomain()
;
		props.put("mail.store.protocol", "imap");
		props.put("mail.imap.host", domaine);
		props.put("mail.imap.port", "143");
		props.put("mail.imap.ssl.enable", "false");
		Session session = Session.getInstance(props);
		
		String username = user.getUsername();
		String password=user.getPassword();
		
		try {
			Store store = session.getStore("imap");
			store.connect(domaine, 143, username, password);
			Folder folder = store.getFolder(dossier);
			folder.open(Folder.READ_ONLY);
			Message[] messages = folder.getMessages();
			request.setAttribute("messages", messages);
			request.setAttribute("mailFolder", folder);
			request.getRequestDispatcher("acceuil.jsp").forward(request, response);
		}
		catch(Exception e) {
			e.printStackTrace();
			request.setAttribute("erreur", "OLana tam nifandray tam serveur " + domaine + " : " + e.getMessage() + "Jerevo ny ao am /etc/resolv.conf");
			request.getRequestDispatcher("acceuil.jsp").forward(request, response);
		}
	}

}
