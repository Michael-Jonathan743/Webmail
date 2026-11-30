import java.io.IOException;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.Login.model.Utilisateur;

@WebServlet("/login")
public class Login extends HttpServlet
{
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException
    {

        String mail = req.getParameter("mail");
        String password = req.getParameter("password");

        try
       {
        	UserManager um = new UserManager(req.getServletContext().getRealPath("/WEB-INF/users.xml"));
            if (um.verifierIdentifiants(mail, password))
            {
                HttpSession session = req.getSession();
                session.setAttribute("utilisateur", mail);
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
        	throw new ServletException("Erreur fichier XML", e);
        }
    }
}