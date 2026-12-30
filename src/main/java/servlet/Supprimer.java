package servlet;

import jakarta.mail.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

import classe.Dove;
import classe.Utilisateur;

@WebServlet("/supprimer")
public class Supprimer extends HttpServlet {
	private static final long serialVersionUID = 1L;

    public Supprimer() 
    {
        super();
    }

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException 
	{
		long uid= Long.parseLong(request.getParameter("id"));
		String mon_dossier=request.getParameter("folder");		
		HttpSession session = request.getSession();
		Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
		
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/Login.jsp");
			return;
		}
		
		try
		{
			Store store = Dove.recuperation_tous(user);
			Folder dossier=store.getFolder(mon_dossier);
			dossier.open(Folder.READ_WRITE);
			UIDFolder uidFolder = (UIDFolder) dossier;
			Message msg= uidFolder.getMessageByUID(uid);
			
			Folder trash = store.getFolder("INBOX.Trash");
			trash.open(Folder.READ_WRITE);
			dossier.copyMessages(new Message[]{msg}, trash);
			trash.close(true);
			
			msg.setFlag(Flags.Flag.DELETED, true);			
			
			dossier.close(true);
            store.close();
            response.sendRedirect(request.getContextPath() + "/dossier?folder=INBOX");
		}
		catch(MessagingException e)
		{
			e.printStackTrace();
		}
	
	}

}
