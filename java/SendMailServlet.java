import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import jakarta.servlet.ServletException;
import java.io.IOException;

import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

import classe.Utilisateur;

@WebServlet("/sendMail")
public class SendMailServlet extends HttpServlet
{
	@Override
	public void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException
	{
		String to = req.getParameter("to");
		String object = req.getParameter("object");
		String message = req.getParameter("message");
		
		Utilisateur user = (Utilisateur) req.getAttribute("utilisateur");
		String domaine = user.getDomain();
		String username = user.getUsername()
;		
		Properties props = new Properties();
		
		props.put("mail.smtp.host", "localhost");
		props.put("mail.smtp.port", "25");
		props.put("mail.smtp.auth", "false");
		
		Session session = Session.getInstance(props);
		
		try
		{
			MimeMessage mail = new MimeMessage(session);
			
			mail.setFrom(new InternetAddress(username + "@" + domaine));
			mail.setRecipient(Message.RecipientType.TO, new InternetAddress(to));
			
			mail.setSubject(object, "UTF-8");
			mail.setText(message, "UTF-8");
			
			Transport.send(mail);
			resp.sendRedirect(req.getContextPath() + "/dossier?folder=INBOX.Sent");
		}
		catch (MessagingException e)
		{
			req.setAttribute("erreur", e.getMessage());
			req.getRequestDispatcher("/sendMail.jsp").forward(req, resp);
		}
	}
}