package classe;

public class Utilisateur {
	private int id;
	private String nom;
	private String mail;
	private String password;

	public Utilisateur(String mail, String password) {
		this.mail = mail;
		this.password = password;
	}

	public Utilisateur(int id, String nom, String mail, String password) {
		this.id = id;
		this.nom = nom;
		this.mail = mail;
		this.password = password;
	}

	public int getId() { return this.id; }
	public void setId(int id) { this.id = id; }

	public String getNom() { return this.nom; }
	public void setNom(String nom) { this.nom = nom; }

	public String getMail() { return this.mail; }
	public String getPassword() { return this.password; }

	public String getUsername() {
		int pos = this.mail.indexOf("@");
		return this.mail.substring(0, pos);
	}

	public String getDomain() {
		int pos = this.mail.indexOf("@");
		return this.mail.substring(pos + 1);
	}
}