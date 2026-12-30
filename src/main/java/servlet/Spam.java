package servlet;

import java.io.IOException;
import java.net.URLEncoder;
import jakarta.mail.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import classe.*;

@WebServlet("/spam")
public class Spam extends HttpServlet
{
	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException
	{
		long uid = Long.parseLong(request.getParameter("id"));
		String nomSource = request.getParameter("folder");
		boolean dejaSpam = "Junk".equals(nomSource);
		String nomDest = dejaSpam ? "INBOX" : "Junk";
		
		HttpSession session = request.getSession();
		Utilisateur user = (Utilisateur) session.getAttribute("utilisateur");
		
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/Login.jsp");
			return;
		}

		try (Store store = Dove.recuperation_tous(user))
		{
			Folder source = store.getFolder(nomSource);
			source.open(Folder.READ_WRITE);

			Folder dest = store.getFolder(nomDest);
			if (!dest.exists()) dest.create(Folder.HOLDS_MESSAGES);

			Message msg = ((UIDFolder) source).getMessageByUID(uid);
			if (msg != null)
			{
				if (dejaSpam) msg.setFlags(new Flags("NonSpam"), true);

				source.copyMessages(new Message[] { msg }, dest);
				msg.setFlag(Flags.Flag.DELETED, true);
			}
			source.close(true);
		}
		catch (MessagingException e)
		{
			throw new ServletException(e);
		}
		response.sendRedirect("dossier?folder=" + URLEncoder.encode(nomSource, "UTF-8"));
	}
}