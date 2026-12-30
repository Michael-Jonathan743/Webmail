package servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import classe.Utilisateur;
import classe.UserManager;

@WebServlet("/register")
public class Register extends HttpServlet {
	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		req.getRequestDispatcher("/Register.jsp").forward(req, resp);
	}

	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp)
			throws ServletException, IOException {
		String nom = req.getParameter("nom");
		String mail = req.getParameter("mail");
		String password = req.getParameter("password");
		String confirm = req.getParameter("confirm");

		try {
			if (nom == null || nom.isBlank()
					|| mail == null || mail.isBlank()
					|| password == null || password.isBlank()) {
				req.setAttribute("erreur", "Tous les champs sont obligatoires.");
				req.getRequestDispatcher("/Register.jsp").forward(req, resp);
				return;
			}

			if (!password.equals(confirm)) {
				req.setAttribute("erreur", "Les mots de passe ne correspondent pas.");
				req.getRequestDispatcher("/Register.jsp").forward(req, resp);
				return;
			}

			UserManager um = new UserManager();
			Utilisateur u = new Utilisateur(mail, password);
			u.setNom(nom);

			if (!um.ajouter(u)) {
				req.setAttribute("erreur", "Email déjà utilisé ou invalide.");
				req.getRequestDispatcher("/Register.jsp").forward(req, resp);
				return;
			}

			resp.sendRedirect(req.getContextPath() + "/Login.jsp");
		} catch (Exception e) {
			throw new ServletException("Erreur lors de l'inscription", e);
		}
	}
}