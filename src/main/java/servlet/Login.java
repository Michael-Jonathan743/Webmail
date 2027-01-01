package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import classe.Utilisateur;
import classe.UserManager;

@WebServlet("/login")
public class Login extends HttpServlet
{
	private static final long serialVersionUID = 1L;

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException
	{
		String mail = req.getParameter("mail");
		String password = req.getParameter("password");

		try
		{
			UserManager um = new UserManager();

			if (um.verifierIdentifiants(mail, password))
			{
				Utilisateur dbUser = um.trouverParEmail(mail);
				Utilisateur sessionUser = new Utilisateur(
						dbUser.getId(),
						dbUser.getNom(),
						dbUser.getMail(),
						password
				);

				HttpSession session = req.getSession();
				session.setAttribute("utilisateur", sessionUser);

				resp.sendRedirect(req.getContextPath() + "/dossier?folder=INBOX");
			}
			else
			{
				req.setAttribute("erreur", "Login ou mot de passe incorrect");
				req.getRequestDispatcher("/Login.jsp").forward(req, resp);
			}
		}
		catch (Exception e)
		{
			throw new ServletException("Erreur base de données", e);
		}
	}

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException
	{
		// Si l'utilisateur est déjà connecté, on le redirige vers la boîte de réception
		HttpSession session = req.getSession(false);
		if (session != null && session.getAttribute("utilisateur") != null)
		{
			resp.sendRedirect(req.getContextPath() + "/dossier?folder=INBOX");
		}
		else
		{
			req.getRequestDispatcher("/Login.jsp").forward(req, resp);
		}
	}
}
