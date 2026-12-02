import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;
import java.io.IOException;
import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;
import classe.Utilisateur; // N'oublie pas l'import

@WebServlet("/sendMail")
public class SendMailServlet extends HttpServlet
{
	@Override
	public void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException
	{
		HttpSession sessionHttp = req.getSession();
		Utilisateur user = (Utilisateur) sessionHttp.getAttribute("utilisateur");

		if (user == null) {
			resp.sendRedirect(req.getContextPath() + "/Login.jsp");
			return;
		}

		String to = req.getParameter("to");
		String object = req.getParameter("object");
		String message = req.getParameter("message");
		
		Properties props = new Properties();
		props.put("mail.smtp.host", "mail." + user.getDomain()); // Utilise le serveur de l'utilisateur
		props.put("mail.smtp.port", "25");
		props.put("mail.smtp.auth", "false");
		
		Session session = Session.getInstance(props);
		
		try
		{
			MimeMessage mail = new MimeMessage(session);
			
			// L'expéditeur est l'utilisateur connecté
			mail.setFrom(new InternetAddress(user.getMail()));
			mail.setRecipient(Message.RecipientType.TO, new InternetAddress(to));
			
			mail.setSubject(object, "UTF-8");
			mail.setText(message, "UTF-8");
			
			Transport.send(mail);
			resp.sendRedirect(req.getContextPath() + "/dossier?folder=INBOX.Sent");
		}
		catch (MessagingException e)
		{
			req.setAttribute("error", e.getMessage());
			req.getRequestDispatcher("/sendMail.jsp").forward(req, resp);
		}
	}
}