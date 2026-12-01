
public class Discussion 
{
	private String pseudo;
    private String type;
    private String dest;

    public Discussion(String pseudo, String type, String dest) 
    {
        this.pseudo = pseudo;
        this.type = type;
        this.dest = dest;
    }

    public String getPseudo() 
    {
        return pseudo;
    }

    public String getType() 
    {
        return type;
    }

    public String getDest() 
    {
        return dest;
    }

}
