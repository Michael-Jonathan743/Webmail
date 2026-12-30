package classe;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;
import classe.Utilisateur;
import classe.Database;

public class UserManager {
	private List<Utilisateur> liste;

	public UserManager() throws SQLException {
		this.liste = new ArrayList<>();
		this.listerTous();
	}

	public List<Utilisateur> listerTous() throws SQLException {
		this.liste.clear();
		String sql = "SELECT id, nom, email, password FROM Users ORDER BY id";

		try (Connection conn = Database.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {
			while (rs.next()) {
				Utilisateur u = new Utilisateur(
						rs.getInt("id"),
						rs.getString("nom"),
						rs.getString("email"),
						rs.getString("password"));
				this.liste.add(u);
			}
		}
		return this.liste;
	}

	public Utilisateur trouverParEmail(String email) throws SQLException {
		String sql = "SELECT id, nom, email, password FROM Users WHERE email = ?";
		try (Connection conn = Database.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, email);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return new Utilisateur(
							rs.getInt("id"),
							rs.getString("nom"),
							rs.getString("email"),
							rs.getString("password"));
				}
			}
		}
		return null;
	}

	public boolean verifierIdentifiants(String email, String passwordClair) throws SQLException {
		Utilisateur u = this.trouverParEmail(email);
		if (u == null) {
			return false;
		}
		return BCrypt.checkpw(passwordClair, u.getPassword());
	}

	public boolean ajouter(Utilisateur user) throws SQLException {
		if (this.trouverParEmail(user.getMail()) != null) {
			return false;
		}
		if (!this.isValidEmail(user.getMail())) {
			return false;
		}

		String sql = "INSERT INTO Users (nom, email, password) VALUES (?, ?, ?)";
		String hash = BCrypt.hashpw(user.getPassword(), BCrypt.gensalt());

		try (Connection conn = Database.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, user.getNom());
			ps.setString(2, user.getMail());
			ps.setString(3, hash);
			return ps.executeUpdate() == 1;
		}
	}

	public void modifier(Utilisateur user) throws SQLException {
		String sql = "UPDATE Users SET nom = ?, email = ?, password = ? WHERE id = ?";
		try (Connection conn = Database.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setString(1, user.getNom());
			ps.setString(2, user.getMail());
			ps.setString(3, user.getPassword());
			ps.setInt(4, user.getId());
			ps.executeUpdate();
		}
	}

	public void supprimer(Utilisateur user) throws SQLException {
		String sql = "DELETE FROM Users WHERE id = ?";
		try (Connection conn = Database.getConnection();
				PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, user.getId());
			ps.executeUpdate();
		}
	}

	private boolean isValidEmail(String email) {
		if (email == null || email.isEmpty()) {
			return false;
		}
		int pos = email.indexOf("@");
		return pos > 0 && pos < email.length() - 1 && email.indexOf("@", pos + 1) == -1;
	}
}