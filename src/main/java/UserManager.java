import org.w3c.dom.*;
import javax.xml.parsers.*;
import java.io.File;
import java.util.ArrayList;

import classe.Utilisateur;

public class UserManager {
	private ArrayList<Utilisateur> utilisateurs;
	private String XMLFile;
	
	public UserManager(String chemin) {
		this.XMLFile = chemin;
		
		System.out.println("Chemin MXL: " + this.XMLFile);
	}
	
	public String trouverMotdepasse(String mail) {
		for (Utilisateur user : this.utilisateurs) {
			if (user.getMail().equals(mail)) {
				return user.getPassword();
			}
		}
		
		return null;
	}
	
	public ArrayList<Utilisateur> chargerUtilisateurs() {
		this.utilisateurs = new ArrayList<>();
		
		try {
			File fichier = new File(this.XMLFile);
			
			if (!fichier.exists()) {
				System.err.println("Fichier XML introuvable : " + this.XMLFile);
				return this.utilisateurs;
			}

			DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
			DocumentBuilder builder = factory.newDocumentBuilder();
			Document document = builder.parse(fichier);
			
			document.getDocumentElement().normalize();

			NodeList liste = document.getElementsByTagName("utilisateur");

			for (int i = 0; i < liste.getLength(); i++) {
				Element element = (Element) liste.item(i);
				String email = element.getElementsByTagName("email").item(0).getTextContent();
				String password = element.getElementsByTagName("password").item(0).getTextContent();

				this.utilisateurs.add(new Utilisateur(email, password));
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return this.utilisateurs;
	}

	public boolean verifierIdentifiants(String email, String password) {
		this.utilisateurs = chargerUtilisateurs();
		String motDePasseStocke = this.trouverMotdepasse(email);
		return motDePasseStocke != null && motDePasseStocke.equals(password);
	}
}