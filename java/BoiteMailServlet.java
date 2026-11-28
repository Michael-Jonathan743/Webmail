package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * Servlet implementation class BoiteMailServlet
 */
@WebServlet("/BoiteMailServlet")
public class BoiteMailServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public BoiteMailServlet() {
        super();
        // TODO Auto-generated constructor stub
    }

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// Chaque mail : { destinataire, date d'envoi, objet, contenu }
		List<String[]> mails = new ArrayList<>();

		mails.add(new String[] { "rakoto@example.com", "25/11/2026 08:15",
		        "Réunion de projet", "Bonjour, la réunion est prévue vendredi à 10h." });
		mails.add(new String[] { "rabe@example.com", "26/11/2026 14:30",
		        "Support de cours", "Voici le support du cours de Java EE." });
		mails.add(new String[] { "soa@example.com", "27/11/2026 09:05",
		        "Devoir à rendre", "N'oublie pas de rendre le devoir avant lundi." });

		// On transmet la liste au JSP
		request.setAttribute("mails", mails);
		request.getRequestDispatcher("/inbox.jsp").forward(request, response);
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// TODO Auto-generated method stub
		doGet(request, response);
	}

}
