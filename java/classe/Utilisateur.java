package classe;

public class Utilisateur {
	private String mail, password;
	
	public Utilisateur(String mail, String password) {
		this.mail = mail;
		this.password = password;
	}
	
	public String getMail() {
		return this.mail;
	}
	
	public String getPassword() {
		return this.password;
	}
	
	public String getUsername() {
		int pos = this.mail.indexOf("@");
		String name = this.mail.substring(0, pos);
		return name;
	}
	
	public String getDomain() {
		int pos = this.mail.indexOf("@");
		String domain = this.mail.substring(pos + 1);
		return domain;
	}
}