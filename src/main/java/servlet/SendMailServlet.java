package servlet;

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
	private static final long serialVersionUID = 1L;

	public SendMailServlet()
	{
		super();
	}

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
		props.put("mail.smtp.host", "mail." + user.getDomain());
		props.put("mail.smtp.port", "25");
		props.put("mail.smtp.auth", "false");
		
		Session sessionSmtp = Session.getInstance(props);
		
		try
		{
            MimeMessage mail = new MimeMessage(sessionSmtp);
            mail.setFrom(new InternetAddress(user.getMail()));
            mail.setRecipient(Message.RecipientType.TO, new InternetAddress(to));
            mail.setSubject(object, "UTF-8");
            mail.setText(message, "UTF-8");

            Transport.send(mail);
            
            System.out.println("Mail sent to  ");
            
            String domain = "mail." + user.getDomain();

            Properties imapProps = new Properties();
            imapProps.put("mail.store.protocol", "imap");
            imapProps.put("mail.imap.host", domain);
            imapProps.put("mail.imap.port", "143");
            imapProps.put("mail.imap.ssl.enable", "false");

            Session imapSession = Session.getInstance(imapProps);
            Store store = imapSession.getStore("imap");
            store.connect(domain, 143, user.getMail(), user.getPassword());

            Folder sent = store.getFolder("INBOX.Sent");
            if (!sent.exists()) {
                sent.create(Folder.HOLDS_MESSAGES);
            }
            sent.open(Folder.READ_WRITE);

            MimeMessage copie = new MimeMessage(sessionSmtp);
            copie.setFrom(new InternetAddress(user.getMail()));
            copie.setRecipient(Message.RecipientType.TO, new InternetAddress(to));
            copie.setSubject(object, "UTF-8");
            copie.setText(message, "UTF-8");
            copie.setSentDate(new java.util.Date());

            sent.appendMessages(new Message[]{ copie });

            sent.close(false);
            store.close();

            resp.sendRedirect(req.getContextPath() + "/dossier?folder=INBOX.Sent");
		}
		catch (MessagingException e)
		{
			req.setAttribute("error", e.getMessage());
			req.getRequestDispatcher("/sendMail.jsp").forward(req, resp);
		}
	}
}