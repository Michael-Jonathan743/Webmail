#!/bin/bash

EMAIL="$1"
PASSWORD="$2"

# Vérifier l'adresse email
if [[ ! "$EMAIL" =~ ^[^@]+@[^@]+\.[^@]+$ ]]; then
    echo "Erreur : adresse email invalide."
    exit 1
fi

DOMAINE="${EMAIL#*@}"
UTILISATEUR="${EMAIL%@*}"

# mverifier oe ao am postfix ve le izy
DOMAINES=$(postconf -h virtual_mailbox_domains)

if ! echo "$DOMAINES" | tr ',' '\n' | grep -Fxq "$DOMAINE"; then
    echo "Erreur : domaine non configuré dans Postfix."
    exit 1
fi

# efa miexiste ve le utilisateur
if grep -q "^${EMAIL}:" /etc/dovecot/passwd; then
    echo "Erreur : cet utilisateur existe déjà."
    exit 1
fi

# Generer le hash 
HASH=$(doveadm pw -s BLF-CRYPT -p "$PASSWORD")

if [ -z "$HASH" ]; then
    echo "Erreur : impossible de générer le hash."
    exit 1
fi

# Ajout de l'utilisateur dans Dovecot
echo "$EMAIL:$HASH" >> /etc/dovecot/passwd

# manamboatra le repertoire
mkdir -p "/home/vmail/$DOMAINE/$UTILISATEUR/mail"
mkdir -p "/var/mail/$DOMAINE"

touch "/var/mail/$DOMAINE/$UTILISATEUR"

# permission
chown -R vmail:vmail "/home/vmail/$DOMAINE/$UTILISATEUR"
chown -R vmail:vmail "/var/mail/$DOMAINE/$UTILISATEUR"
chmod 700 "/home/vmail/$DOMAINE/$UTILISATEUR"
chmod 600 "/var/mail/$DOMAINE/$UTILISATEUR"

# Nettoyer la variable du mot de passe
unset PASSWORD

echo "Utilisateur créé avec succès : $EMAIL"